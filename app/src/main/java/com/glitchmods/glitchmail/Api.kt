package com.glitchmods.glitchmail

import android.os.SystemClock
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.FormBody
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.MultipartBody
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONObject
import java.io.IOException
import java.util.concurrent.TimeUnit

/** Status server Android dari website (kill switch + update). */
data class ServerState(
    val serverOn: Boolean = true,
    val title: String = "",
    val message: String = "",
    val untilTs: Long? = null,
    val nowTs: Long = 0,
    val countdown: Boolean = true,
    val minCode: Int = 0,
    val latestCode: Int = 0,
    val updateUrl: String = "",
    val updateMsg: String = "",
    val fetchedAt: Long = SystemClock.elapsedRealtime(),
) {
    /** Sisa detik menuju perkiraan selesai (null bila tidak ada). */
    fun remainingSec(): Long? {
        val u = untilTs ?: return null
        val elapsed = (SystemClock.elapsedRealtime() - fetchedAt) / 1000
        return (u - nowTs - elapsed).coerceAtLeast(0)
    }
}

fun parseState(j: JSONObject?): ServerState {
    if (j == null) return ServerState()
    return ServerState(
        serverOn = j.optBoolean("server_on", true),
        title = j.optString("title"),
        message = j.optString("message"),
        untilTs = if (j.isNull("until_ts")) null else j.optLong("until_ts"),
        nowTs = j.optLong("now_ts"),
        countdown = j.optBoolean("countdown", true),
        minCode = j.optInt("min_code"),
        latestCode = j.optInt("latest_code"),
        updateUrl = j.optString("update_url"),
        updateMsg = j.optString("update_msg"),
    )
}

sealed class ApiResult {
    data class Ok(val json: JSONObject) : ApiResult()
    data class Maintenance(val state: ServerState) : ApiResult()
    data class UpdateRequired(val state: ServerState) : ApiResult()
    object Unauthorized : ApiResult()
    data class Error(val code: String, val message: String) : ApiResult()
}

/** Hasil unduhan file dari server (CSV, Excel, backup). */
sealed class DlResult {
    class File(val bytes: ByteArray, val name: String, val mime: String) : DlResult()
    class Fail(val result: ApiResult) : DlResult()
}

class Api(private val store: Store) {
    private val http = OkHttpClient.Builder()
        .connectTimeout(10, TimeUnit.SECONDS)
        .readTimeout(30, TimeUnit.SECONDS)
        .writeTimeout(60, TimeUnit.SECONDS)
        .build()
    private val jsonType = "application/json; charset=utf-8".toMediaType()

    /** GET bila body null, selain itu POST JSON. */
    suspend fun call(path: String, body: JSONObject? = null, auth: Boolean = true): ApiResult =
        exec(path, auth) { rb -> if (body != null) rb.post(body.toString().toRequestBody(jsonType)) else rb.get() }

    /** POST form biasa (dipakai live chat). */
    suspend fun form(path: String, fields: Map<String, String>): ApiResult = exec(path, true) { rb ->
        val fb = FormBody.Builder()
        fields.forEach { (k, v) -> fb.add(k, v) }
        rb.post(fb.build())
    }

    /** POST multipart dengan satu file (foto profil, bukti transfer, foto chat). */
    suspend fun multipart(
        path: String, fields: Map<String, String>, fileField: String, fileName: String, mime: String, bytes: ByteArray,
    ): ApiResult = exec(path, true) { rb ->
        val mb = MultipartBody.Builder().setType(MultipartBody.FORM)
        fields.forEach { (k, v) -> mb.addFormDataPart(k, v) }
        mb.addFormDataPart(fileField, fileName, bytes.toRequestBody(mime.toMediaType()))
        rb.post(mb.build())
    }

    private suspend fun exec(path: String, auth: Boolean, build: (Request.Builder) -> Request.Builder): ApiResult =
        withContext(Dispatchers.IO) {
            try {
                val rb = Request.Builder()
                    .url(Config.BASE_URL + "api/" + path)
                    .header("Accept", "application/json")
                    .header("X-App-Version", BuildConfig.VERSION_CODE.toString())
                    .header("X-Device-Id", store.deviceId)
                // Header khusus (bukan Authorization) karena sebagian hosting membuang header Authorization.
                if (auth) store.token?.let { rb.header("X-Auth-Token", it) }

                http.newCall(build(rb).build()).execute().use { r ->
                    val txt = r.body?.string().orEmpty()
                    val j = try {
                        JSONObject(txt)
                    } catch (e: Exception) {
                        return@use ApiResult.Error("bad_response", "Respons server tidak valid (HTTP ${r.code}).")
                    }
                    val err = j.optString("error")
                    when {
                        r.code == 503 && err == "maintenance" -> ApiResult.Maintenance(parseState(j.optJSONObject("state")))
                        r.code == 426 -> ApiResult.UpdateRequired(parseState(j.optJSONObject("state")))
                        r.code == 401 && err == "unauthorized" -> ApiResult.Unauthorized
                        j.optBoolean("ok") -> ApiResult.Ok(j)
                        else -> {
                            // Live chat memakai field "error" sebagai kalimat; endpoint lain memakai "message".
                            val msg = j.optString("message").ifBlank { if (err.contains(' ')) err else "Terjadi kesalahan." }
                            ApiResult.Error(err, msg)
                        }
                    }
                }
            } catch (e: IOException) {
                ApiResult.Error("network", "Tidak ada koneksi ke server.")
            }
        }

    /** Unduh file dari api/panel_dl.php. Bila [upload] diisi, dikirim sebagai multipart (mis. membuka backup .gmb). */
    suspend fun download(path: String, upload: Triple<String, String, ByteArray>? = null, fields: Map<String, String> = emptyMap()): DlResult =
        withContext(Dispatchers.IO) {
            try {
                val rb = Request.Builder().url(Config.BASE_URL + "api/" + path)
                    .header("X-App-Version", BuildConfig.VERSION_CODE.toString())
                    .header("X-Device-Id", store.deviceId)
                store.token?.let { rb.header("X-Auth-Token", it) }
                if (upload != null) {
                    val mb = MultipartBody.Builder().setType(MultipartBody.FORM)
                    fields.forEach { (k, v) -> mb.addFormDataPart(k, v) }
                    mb.addFormDataPart(upload.first, upload.second, upload.third.toRequestBody("application/octet-stream".toMediaType()))
                    rb.post(mb.build())
                } else {
                    rb.get()
                }
                http.newCall(rb.build()).execute().use { r ->
                    val type = r.header("Content-Type").orEmpty()
                    if (r.isSuccessful && !type.startsWith("application/json")) {
                        val cd = r.header("Content-Disposition").orEmpty()
                        val name = Regex("filename=\"?([^\";]+)\"?").find(cd)?.groupValues?.get(1) ?: "unduhan.bin"
                        return@use DlResult.File(r.body?.bytes() ?: ByteArray(0), name, type.substringBefore(';').ifBlank { "application/octet-stream" })
                    }
                    val txt = r.body?.string().orEmpty()
                    val j = try { JSONObject(txt) } catch (e: Exception) {
                        return@use DlResult.Fail(ApiResult.Error("bad_response", "Respons server tidak valid (HTTP ${r.code})."))
                    }
                    val err = j.optString("error")
                    DlResult.Fail(
                        when {
                            r.code == 503 && err == "maintenance" -> ApiResult.Maintenance(parseState(j.optJSONObject("state")))
                            r.code == 426 -> ApiResult.UpdateRequired(parseState(j.optJSONObject("state")))
                            r.code == 401 && err == "unauthorized" -> ApiResult.Unauthorized
                            else -> ApiResult.Error(err, j.optString("message").ifBlank { "Unduhan gagal." })
                        },
                    )
                }
            } catch (e: IOException) {
                DlResult.Fail(ApiResult.Error("network", "Tidak ada koneksi ke server."))
            }
        }
}
