package com.glitchmods.glitchmail

import android.app.Activity
import android.app.Application
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.os.Build
import android.os.SystemClock
import android.widget.Toast
import androidx.core.content.FileProvider
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.text.font.FontFamily
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.google.firebase.messaging.FirebaseMessaging
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.io.File

sealed interface Screen {
    object Loading : Screen
    data class Offline(val message: String) : Screen
    data class Maintenance(val s: ServerState) : Screen
    data class Update(val s: ServerState) : Screen
    object Login : Screen
    object Main : Screen
}

/** Halaman di layar masuk (sebelum login), mengikuti website: masuk, daftar, verifikasi, lupa password. */
enum class AuthMode { Login, Register, Verify, ForgotEmail, ForgotReset }

/** Halaman dalam yang dibuka dari menu. */
enum class Route {
    Notifs, Harga, Rules, Leaderboard, Faq, Misi, Telegram, AutoWd, Verify, Referral, StorBulk, MemberChat,
    Staff, StaffReview, StaffWd, StaffChat, StaffChatRoom, StaffAppeals, StaffUsers, StaffAnn, StaffBlacklist, StaffAudit, StaffStats, Panel,
}

/** Satu halaman panel (menu staf/owner yang digambar dari JSON server). */
data class PanelRef(val key: String, val query: String = "")

data class NotifItem(val id: Long, val title: String, val body: String, val time: String, val read: Boolean)
data class DialogInfo(val title: String, val message: String, val ok: Boolean)

/** Isi satu percakapan live chat (milik member atau ruang staf). */
class ChatState {
    val msgs = mutableStateListOf<JSONObject>()
    var lastId = 0L
    var raw by mutableStateOf<JSONObject?>(null)
    var info by mutableStateOf<JSONObject?>(null)
    var error by mutableStateOf<String?>(null)

    fun reset() {
        msgs.clear(); lastId = 0; raw = null; info = null; error = null
    }

    fun apply(j: JSONObject) {
        error = null
        raw = j
        info = j.optJSONObject("thread")
        val status = info?.optString("status") ?: ""
        if (info == null || status == "closed") {
            msgs.clear(); lastId = 0
            return
        }
        for (m in j.optJSONArray("messages").objs()) {
            val id = m.optLong("id")
            if (msgs.none { it.optLong("id") == id }) msgs.add(m)
            if (id > lastId) lastId = id
        }
    }
}

/** Baca foto dari galeri, kecilkan, dan jadikan JPEG supaya ringan diunggah. */
fun readImageJpeg(app: Application, uri: Uri, maxDim: Int): ByteArray? {
    val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    app.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
    var sample = 1
    while (bounds.outWidth / sample > maxDim * 2 || bounds.outHeight / sample > maxDim * 2) sample *= 2
    val opts = BitmapFactory.Options().apply { inSampleSize = sample }
    val bmp = app.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, opts) } ?: return null
    val scale = minOf(1f, maxDim / maxOf(bmp.width, bmp.height).toFloat())
    val out = if (scale < 1f) {
        Bitmap.createScaledBitmap(bmp, (bmp.width * scale).toInt().coerceAtLeast(1), (bmp.height * scale).toInt().coerceAtLeast(1), true)
    } else bmp
    val bos = ByteArrayOutputStream()
    out.compress(Bitmap.CompressFormat.JPEG, 85, bos)
    return bos.toByteArray()
}

class AppViewModel(app: Application) : AndroidViewModel(app) {
    private val store = Store(app)
    private val api = Api(store)

    var screen by mutableStateOf<Screen>(Screen.Loading)
        private set
    var loginBusy by mutableStateOf(false)
        private set
    var loginError by mutableStateOf<String?>(null)
        private set
    var need2fa by mutableStateOf(false)
        private set
    var fontFamily by mutableStateOf<FontFamily?>(null)
        private set

    /** Pilihan tema: auto / dark / light. */
    var themeMode by mutableStateOf("auto")
        private set
    fun setTheme(m: String) { themeMode = m; store.theme = m }

    /** Client ID Web dari website; null bila login Google belum diaktifkan di website. */
    var googleClientId by mutableStateOf<String?>(null)
        private set

    /** ID token Google yang menunggu kode 2FA (akun staf ber-2FA). */
    var pendingGoogle by mutableStateOf<String?>(null)
        private set

    /** Halaman aktif di layar masuk + email yang sedang diproses (daftar/lupa password) + pesan info. */
    private var _authMode by mutableStateOf(AuthMode.Login)
    val authMode: AuthMode get() = _authMode
    var authEmail by mutableStateOf("")
        private set

    /** Kode referal dari link undangan aplikasi (glitchmail://ref?code=... atau .../r.php?c=...), menunggu dipakai di layar Daftar. */
    var pendingRef by mutableStateOf(store.pendingRef)
        private set

    /** Link undangan dibuka: simpan kodenya lalu arahkan ke layar Daftar. Akun yang sudah login tidak memakai kode lagi. */
    fun onReferralLink(raw: String?) {
        val c = raw.orEmpty().filter { it.isLetterOrDigit() }.lowercase().take(12)
        if (c.isEmpty()) return
        if (store.token != null) {
            dialog = DialogInfo("Kamu sudah punya akun", "Kode referal hanya berlaku untuk pendaftaran akun baru.", false)
            return
        }
        store.pendingRef = c
        pendingRef = c
        loginError = null
        authInfo = null
        _authMode = AuthMode.Register
    }

    private fun clearPendingRef() {
        store.pendingRef = null
        pendingRef = null
    }
    var authInfo by mutableStateOf<String?>(null)
        private set

    /** 0 Beranda, 1 Riwayat, 2 Stor, 3 Dompet, 4 Saya */
    var tab by mutableStateOf(0)
        private set
    val stack = mutableStateListOf<Route>()

    /** Data tiap menu (JSON dari API). Kunci member = nama aksi; kunci staf diawali "s_". */
    val data = mutableStateMapOf<String, JSONObject>()
    private val extras = HashMap<String, String>()
    private val endpoints = HashMap<String, String>()
    private val actions = HashMap<String, String>()
    val home: JSONObject? get() = data["home"]
    var unread by mutableStateOf(0)
        private set
    val notifs = mutableStateListOf<NotifItem>()

    var busy by mutableStateOf(false)
        private set
    var dialog by mutableStateOf<DialogInfo?>(null)
        private set
    private var _bulkReport by mutableStateOf<JSONObject?>(null)
    val bulkReport: JSONObject? get() = _bulkReport

    /* ---------- Panel staf/owner (halaman native dari JSON server) ---------- */
    val panelStack = mutableStateListOf<PanelRef>()
    val panelErr = mutableStateMapOf<String, String>()
    fun panelStore(r: PanelRef) = "p_" + r.key + r.query

    /** Pesan sambutan referral (sekali per login, sama dengan popup website). */
    var welcomeVisible by mutableStateOf(false)
        private set
    fun dismissWelcome() { welcomeVisible = false }

    val memberChat = ChatState()
    val staffChat = ChatState()
    var staffThreadId by mutableStateOf(0)
        private set

    val staffRole: String get() = home?.optJSONObject("user")?.optString("role") ?: "member"
    val isStaff: Boolean get() = staffRole == "owner" || staffRole == "admin" || staffRole == "reseller"
    val staffBadge: Int
        get() {
            val c = data["s_overview"]?.optJSONObject("counts") ?: return 0
            return c.optInt("review") + c.optInt("withdrawals") + c.optInt("appeals") + c.optInt("chat_waiting")
        }

    fun authToken(): String? = store.token
    fun dismissDialog() { dialog = null }
    fun setBulkReport(j: JSONObject?) { _bulkReport = j }
    fun showError(title: String, msg: String) { dialog = DialogInfo(title, msg, false) }

    init {
        themeMode = store.theme
        start()
        viewModelScope.launch { FontLoader.load(app)?.let { fontFamily = it } }
        // Cek status server tiap 30 detik (15 detik saat layar maintenance) supaya kill switch langsung terasa.
        viewModelScope.launch {
            var tick = 0
            while (true) {
                delay(if (screen is Screen.Maintenance) 15_000L else 30_000L)
                tick++
                checkStatus(false)
                if (screen is Screen.Main) {
                    refreshHome()
                    if (isStaff) sload("overview")
                    if (tick % 2 == 0) loadNotifs()
                }
            }
        }
    }

    fun start() {
        screen = Screen.Loading
        viewModelScope.launch { checkStatus(true) }
    }

    private suspend fun checkStatus(initial: Boolean) {
        when (val r = api.call("app_status.php", auth = false)) {
            is ApiResult.Ok -> {
                val s = parseState(r.json.optJSONObject("state"))
                googleClientId = r.json.str("google_client_id")?.takeIf { it.isNotBlank() }
                when {
                    !s.serverOn -> screen = Screen.Maintenance(s)
                    s.minCode > BuildConfig.VERSION_CODE -> screen = Screen.Update(s)
                    else -> {
                        val cur = screen
                        if (cur is Screen.Maintenance || cur is Screen.Update || cur is Screen.Loading || cur is Screen.Offline) enterApp()
                    }
                }
            }
            is ApiResult.Maintenance -> screen = Screen.Maintenance(r.state)
            is ApiResult.UpdateRequired -> screen = Screen.Update(r.state)
            is ApiResult.Error -> if (initial || screen is Screen.Loading) screen = Screen.Offline(r.message)
            is ApiResult.Unauthorized -> {}
        }
    }

    private fun enterApp() {
        if (store.token == null) {
            screen = Screen.Login
        } else {
            screen = Screen.Main
            registerPush()
            refreshHome()
            loadNotifs()
            pendingPushUrl?.let { pendingPushUrl = null; openFromPush(it) }
        }
    }

    /** Tangani hasil umum (maintenance, wajib update, sesi habis). Mengembalikan Ok bila sukses, null bila sudah ditangani. */
    private fun gate(r: ApiResult): ApiResult.Ok? = when (r) {
        is ApiResult.Ok -> r
        is ApiResult.Maintenance -> { screen = Screen.Maintenance(r.state); null }
        is ApiResult.UpdateRequired -> { screen = Screen.Update(r.state); null }
        is ApiResult.Unauthorized -> { localLogout("Sesi berakhir. Silakan masuk lagi."); null }
        is ApiResult.Error -> { if (r.code == "blocked") localLogout(r.message); null }
    }

    private fun localLogout(message: String?) {
        store.token = null
        data.clear()
        unread = 0
        notifs.clear()
        stack.clear()
        panelStack.clear()
        panelErr.clear()
        welcomeVisible = false
        memberChat.reset()
        staffChat.reset()
        tab = 0
        need2fa = false
        pendingGoogle = null
        dialog = null
        _bulkReport = null
        loginError = message
        screen = Screen.Login
    }

    fun login(email: String, password: String, code: String) {
        if (loginBusy) return
        loginBusy = true
        loginError = null
        pendingGoogle = null
        viewModelScope.launch {
            val body = JSONObject()
                .put("email", email.trim())
                .put("password", password)
                .put("device_name", "${Build.MANUFACTURER} ${Build.MODEL}")
            if (code.isNotBlank()) body.put("code", code.trim())
            when (val r = api.call("login.php", body, auth = false)) {
                is ApiResult.Ok -> {
                    store.token = r.json.getString("token")
                    need2fa = false
                    enterApp()
                }
                is ApiResult.Maintenance -> screen = Screen.Maintenance(r.state)
                is ApiResult.UpdateRequired -> screen = Screen.Update(r.state)
                is ApiResult.Error -> {
                    if (r.code == "need_2fa") need2fa = true
                    loginError = r.message
                }
                is ApiResult.Unauthorized -> loginError = "Gagal masuk."
            }
            loginBusy = false
        }
    }

    /**
     * Masuk dengan Google langsung di HP (pilih akun di jendela Google, tanpa browser).
     * Butuh OAuth client Android (package + SHA-1) di Google Cloud. Bila gagal karena itu, otomatis pindah ke login lewat browser.
     */
    fun loginWithGoogle(activity: Activity, ref: String = "") {
        googleRef = ref.filter { it.isLetterOrDigit() }.lowercase().take(12)
        val cid = googleClientId
        if (loginBusy) return
        if (cid.isNullOrBlank()) {
            loginError = "Login Google belum diaktifkan di website."
            return
        }
        loginBusy = true
        loginError = null
        viewModelScope.launch {
            try {
                val token = GoogleLogin.idToken(activity, cid)
                if (token == null) openGoogleInBrowser(activity) else googleExchange(token, "id_token", "")
            } catch (e: GetCredentialCancellationException) {
                // dibatalkan pengguna
            } catch (e: GetCredentialException) {
                // Paling sering: SHA-1 APK belum terdaftar sebagai client Android. Pakai jalur browser agar tetap bisa masuk.
                openGoogleInBrowser(activity)
            } catch (e: kotlinx.coroutines.CancellationException) {
                throw e
            } catch (e: Exception) {
                loginError = "Login Google gagal: ${e.javaClass.simpleName} ${e.message ?: ""}".trim()
            }
            loginBusy = false
        }
    }

    /** Cadangan: login Google lewat website di browser (tanpa SHA-1). Hasilnya kembali lewat onGoogleReturn. */
    private fun openGoogleInBrowser(activity: Activity) {
        try {
            androidx.browser.customtabs.CustomTabsIntent.Builder().build()
                .launchUrl(activity, android.net.Uri.parse(Config.BASE_URL + "google_login.php?app=1&hw=" + store.deviceId + if (googleRef.isNotEmpty()) "&ref=" + googleRef else ""))
        } catch (e: Exception) {
            loginError = "Tidak bisa membuka browser: ${e.message ?: e.javaClass.simpleName}"
        }
    }

    /** Browser mengembalikan tiket (sukses) atau pesan error. Tiket ditukar dengan token aplikasi. */
    fun onGoogleReturn(ticket: String?, error: String?) {
        if (!error.isNullOrBlank()) {
            loginError = error
            return
        }
        if (ticket.isNullOrBlank()) return
        if (loginBusy) return
        loginBusy = true
        loginError = null
        viewModelScope.launch {
            googleExchange(ticket, "ticket", "")
            loginBusy = false
        }
    }

    /** Langkah kedua untuk akun staf ber-2FA: kirim ulang ID token yang sama bersama kode 2FA. */
    fun googleSubmit2fa(code: String) {
        val token = pendingGoogle ?: return
        if (loginBusy) return
        loginBusy = true
        loginError = null
        viewModelScope.launch {
            googleExchange(token, pendingGoogleKind, code)
            loginBusy = false
        }
    }

    private var pendingGoogleKind = "ticket"

    /** Kode referal dari layar Daftar untuk pendaftaran baru lewat Google (jalur native dan jalur browser). */
    private var googleRef = ""

    private suspend fun googleExchange(value: String, kind: String, code: String) {
        val body = JSONObject().put(kind, value).put("device_name", "${Build.MANUFACTURER} ${Build.MODEL}")
        if (code.isNotBlank()) body.put("code", code.trim())
        if (kind == "id_token" && googleRef.isNotEmpty()) body.put("ref", googleRef)
        when (val r = api.call("google_login.php", body, auth = false)) {
            is ApiResult.Ok -> {
                store.token = r.json.getString("token")
                need2fa = false
                pendingGoogle = null
                googleRef = ""
                clearPendingRef()
                enterApp()
            }
            is ApiResult.Maintenance -> screen = Screen.Maintenance(r.state)
            is ApiResult.UpdateRequired -> screen = Screen.Update(r.state)
            is ApiResult.Error -> {
                if (r.code == "need_2fa") {
                    need2fa = true
                    pendingGoogle = value
                    pendingGoogleKind = kind
                }
                loginError = r.message
            }
            is ApiResult.Unauthorized -> loginError = "Gagal masuk."
        }
    }

    /* ---------- Daftar, verifikasi email, lupa password (API website) ---------- */

    fun setAuthMode(m: AuthMode) {
        _authMode = m
        loginError = null
        authInfo = null
        need2fa = false
        pendingGoogle = null
    }

    /** Hasil gagal umum untuk layar masuk. */
    private fun authFail(r: ApiResult) {
        when (r) {
            is ApiResult.Maintenance -> screen = Screen.Maintenance(r.state)
            is ApiResult.UpdateRequired -> screen = Screen.Update(r.state)
            is ApiResult.Error -> loginError = r.message
            else -> loginError = "Terjadi kesalahan. Coba lagi."
        }
    }

    private fun deviceName() = "${Build.MANUFACTURER} ${Build.MODEL}"

    private fun authLaunch(block: suspend () -> Unit) {
        if (loginBusy) return
        loginBusy = true
        loginError = null
        authInfo = null
        viewModelScope.launch {
            try {
                block()
            } finally {
                loginBusy = false
            }
        }
    }

    private fun finishLogin(r: ApiResult.Ok) {
        store.token = r.json.getString("token")
        need2fa = false
        pendingGoogle = null
        _authMode = AuthMode.Login
        clearPendingRef()
        enterApp()
        // Server menolak memasang kode referral (batas keamanan pendaftaran): beri tahu, akun tetap dibuat.
        val note = r.json.optString("ref_note")
        if (note.isNotBlank()) dialog = DialogInfo("Info referral", note, false)
    }

    fun register(name: String, email: String, password: String, ref: String) = authLaunch {
        val body = JSONObject().put("name", name.trim()).put("email", email.trim()).put("password", password)
            .put("ref", ref.trim()).put("device_name", deviceName())
        when (val r = api.call("register.php", body, auth = false)) {
            is ApiResult.Ok -> {
                if (r.json.optBoolean("need_verify")) {
                    authEmail = email.trim().lowercase()
                    _authMode = AuthMode.Verify
                    authInfo = r.json.optString("message")
                } else finishLogin(r)
            }
            else -> authFail(r)
        }
    }

    fun verifyRegister(code: String) = authLaunch {
        val body = JSONObject().put("email", authEmail).put("code", code.trim()).put("device_name", deviceName())
        when (val r = api.call("register_verify.php", body, auth = false)) {
            is ApiResult.Ok -> finishLogin(r)
            else -> authFail(r)
        }
    }

    fun resendRegisterCode() = authLaunch {
        val body = JSONObject().put("email", authEmail).put("action", "resend")
        when (val r = api.call("register_verify.php", body, auth = false)) {
            is ApiResult.Ok -> authInfo = r.json.optString("message")
            else -> authFail(r)
        }
    }

    fun forgotSend(email: String) = authLaunch {
        val body = JSONObject().put("email", email.trim()).put("action", "send")
        when (val r = api.call("forgot.php", body, auth = false)) {
            is ApiResult.Ok -> {
                authEmail = email.trim().lowercase()
                _authMode = AuthMode.ForgotReset
                authInfo = r.json.optString("message")
            }
            else -> authFail(r)
        }
    }

    fun forgotResend() = authLaunch {
        val body = JSONObject().put("email", authEmail).put("action", "send")
        when (val r = api.call("forgot.php", body, auth = false)) {
            is ApiResult.Ok -> authInfo = "Jika email terdaftar, kode baru sudah dikirim."
            else -> authFail(r)
        }
    }

    fun forgotReset(code: String, password: String, password2: String) {
        if (password.length < 8) {
            loginError = "Password baru minimal 8 karakter."
            return
        }
        if (password != password2) {
            loginError = "Konfirmasi password tidak sama."
            return
        }
        authLaunch {
            val body = JSONObject().put("email", authEmail).put("action", "reset").put("code", code.trim()).put("password", password)
            when (val r = api.call("forgot.php", body, auth = false)) {
                is ApiResult.Ok -> {
                    _authMode = AuthMode.Login
                    authInfo = "Password berhasil diubah. Silakan masuk."
                }
                else -> authFail(r)
            }
        }
    }

    fun logout() {
        viewModelScope.launch {
            api.call("logout.php", JSONObject())
            localLogout(null)
        }
    }

    /* ---------- Navigasi ---------- */

    private var pendingPushUrl: String? = null

    /** Dipanggil saat notifikasi diketuk. Url berasal dari server (lihat notify()/notify_staff() di website). */
    fun openFromPush(url: String) {
        if (screen !is Screen.Main) {
            pendingPushUrl = url // aplikasi belum siap/login: jalankan setelah masuk
            return
        }
        val key = url.substringBefore('?').substringBefore('#').removeSuffix(".php").trim('/')
        selectTab(0)
        when (key) {
            "history" -> selectTab(1)
            "wallet" -> selectTab(3)
            "misi" -> open(Route.Misi)
            "referral" -> open(Route.Referral)
            "chat" -> open(Route.MemberChat)
            "chat_staff" -> open(Route.StaffChat)
            "review" -> open(Route.StaffReview)
            "withdrawals" -> open(Route.StaffWd)
            "banding" -> open(Route.StaffAppeals)
            "users" -> open(Route.StaffUsers)
            "pengumuman" -> open(Route.StaffAnn)
            "audit" -> open(Route.StaffAudit)
            "audit_saldo", "penyimpanan", "keamanan", "kendali", "pengawasan", "laporan", "backup", "android", "maintenance", "settings" -> openPanel(key)
            else -> if (key != "dashboard" && key != "") open(Route.Notifs)
        }
    }

    fun selectTab(i: Int) {
        stack.clear()
        panelStack.clear()
        tab = i
        when (i) {
            0, 4 -> { refreshHome(); if (isStaff) sload("overview") }
            1 -> load("history")
            2 -> load("stor_info")
            3 -> load("wallet")
        }
    }

    fun open(r: Route) {
        stack.add(r)
        when (r) {
            Route.Notifs -> loadNotifs()
            Route.Harga -> load("harga")
            Route.Rules -> load("rules")
            Route.Leaderboard -> load("leaderboard")
            Route.Faq -> load("faq")
            Route.Misi -> load("misi")
            Route.Telegram -> load("telegram")
            Route.AutoWd -> load("autowd")
            Route.Verify -> load("verify_status")
            Route.Referral -> load("referral")
            Route.StorBulk -> { _bulkReport = null; load("stor_info") }
            Route.MemberChat -> memberChat.reset()
            Route.Staff -> sload("overview")
            Route.StaffReview -> sload("review", "&status=pending")
            Route.StaffWd -> sload("wd")
            Route.StaffChat -> loadThreads()
            Route.StaffChatRoom -> {}
            Route.StaffAppeals -> sload("appeals")
            Route.StaffUsers -> sload("users")
            Route.StaffAnn -> sload("ann")
            Route.StaffBlacklist -> sload("blacklist")
            Route.StaffAudit -> sload("audit")
            Route.StaffStats -> sload("stats")
            Route.Panel -> {}
        }
    }

    fun openChatRoom(threadId: Int) {
        staffThreadId = threadId
        staffChat.reset()
        stack.add(Route.StaffChatRoom)
    }

    /** Kembali satu halaman. Mengembalikan false bila sudah di halaman utama. */
    fun back(): Boolean {
        if (stack.isNotEmpty()) {
            val gone = stack.removeAt(stack.lastIndex)
            if (gone == Route.Panel && panelStack.isNotEmpty()) panelStack.removeAt(panelStack.lastIndex)
            return true
        }
        return false
    }

    /* ---------- Data ---------- */

    fun refreshHome() {
        viewModelScope.launch {
            val ok = gate(api.call("app.php?a=home")) ?: return@launch
            data["home"] = ok.json
            unread = ok.json.optInt("unread")
            if (isStaff && data["s_overview"] == null) sload("overview")
            val w = ok.json.optJSONObject("welcome")
            // Sama dengan website: popup referral berrobot muncul sekali setelah login untuk SEMUA peran
            // (member, reseller, admin, owner), selama Owner tidak mematikannya di Pengaturan.
            if (!store.welcomeDone) {
                store.welcomeDone = true
                if (w?.optBoolean("on", true) != false) welcomeVisible = true
            }
        }
    }

    /** Muat data menu. ep = endpoint ("app.php" atau "staff.php"), store = kunci penyimpanan. */
    fun load(key: String, extra: String = "", ep: String = "app.php", store: String = key) {
        extras[store] = extra
        endpoints[store] = ep
        actions[store] = key
        viewModelScope.launch {
            val ok = gate(api.call("$ep?a=$key$extra")) ?: return@launch
            data[store] = ok.json
        }
    }

    /** Muat data menu staf; disimpan di data["s_<key>"]. */
    fun sload(key: String, extra: String = "") = load(key, extra, "staff.php", "s_$key")

    private fun reload(store: String) {
        val ep = endpoints[store]
        if (ep == null) load(store) else load(actions[store] ?: store, extras[store] ?: "", ep, store)
    }

    /** Buka menu staf: menu bawaan ke layar khusus, selebihnya ke halaman panel native. */
    fun openMenu(key: String) {
        when (key) {
            "review" -> open(Route.StaffReview)
            "withdrawals" -> open(Route.StaffWd)
            "chat_admin" -> open(Route.StaffChat)
            "banding" -> open(Route.StaffAppeals)
            "users" -> open(Route.StaffUsers)
            "pengumuman" -> open(Route.StaffAnn)
            "stats" -> open(Route.StaffStats)
            "kelola_blacklist" -> open(Route.StaffBlacklist)
            "audit" -> open(Route.StaffAudit)
            else -> openPanel(key)
        }
    }

    fun openPanel(key: String, query: String = "") {
        val r = PanelRef(key, query)
        panelStack.add(r)
        stack.add(Route.Panel)
        loadPanel(r)
    }

    fun loadPanel(r: PanelRef) {
        val st = panelStore(r)
        panelErr.remove(st)
        extras[st] = r.query
        endpoints[st] = "panel.php"
        actions[st] = r.key
        viewModelScope.launch {
            when (val res = api.call("panel.php?a=${r.key}${r.query}")) {
                is ApiResult.Ok -> data[st] = res.json
                is ApiResult.Error -> panelErr[st] = res.message
                else -> gate(res)
            }
        }
    }

    /** Ganti isi halaman yang sedang dibuka dengan parameter baru (mis. bulan lain, periode lain). */
    fun panelNavigate(query: String) {
        val cur = panelStack.lastOrNull() ?: return
        val r = PanelRef(cur.key, if (query.isBlank()) "" else "&$query")
        panelStack[panelStack.lastIndex] = r
        loadPanel(r)
    }

    fun panelAct(r: PanelRef, doName: String, body: JSONObject) {
        act("${r.key}&do=$doName", body, listOf(panelStore(r)), "Berhasil", true, "panel.php")
    }

    private fun shareFile(f: DlResult.File) {
        val dir = File(getApplication<Application>().cacheDir, "dl").apply { mkdirs() }
        dir.listFiles()?.forEach { if (System.currentTimeMillis() - it.lastModified() > 3600_000L) it.delete() }
        val safe = f.name.replace(Regex("[^A-Za-z0-9._-]"), "_")
        val out = File(dir, safe)
        out.writeBytes(f.bytes)
        val app = getApplication<Application>()
        val uri = FileProvider.getUriForFile(app, app.packageName + ".files", out)
        val send = Intent(Intent.ACTION_SEND).apply {
            type = f.mime
            putExtra(Intent.EXTRA_STREAM, uri)
            putExtra(Intent.EXTRA_SUBJECT, f.name)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        val chooser = Intent.createChooser(send, "Simpan atau bagikan " + f.name).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        app.startActivity(chooser)
    }

    private fun dlResult(r: DlResult, refresh: PanelRef?) {
        when (r) {
            is DlResult.File -> {
                try {
                    shareFile(r)
                    Toast.makeText(getApplication(), "File siap: " + r.name, Toast.LENGTH_SHORT).show()
                } catch (e: Exception) {
                    dialog = DialogInfo("Tidak bisa dibuka", "File tidak bisa disimpan: ${e.message ?: e.javaClass.simpleName}", false)
                }
                if (refresh != null) reload(panelStore(refresh))
            }
            is DlResult.Fail -> when (val x = r.result) {
                is ApiResult.Error -> dialog = DialogInfo("Unduhan gagal", x.message, false)
                else -> gate(x)
            }
        }
    }

    /** Unduh file panel (CSV, Excel, backup) lalu buka pemilih Simpan/Bagikan. */
    fun panelDownload(r: PanelRef, kind: String, params: Map<String, String>) {
        if (busy) return
        busy = true
        viewModelScope.launch {
            val q = params.entries.joinToString("") { "&" + it.key + "=" + java.net.URLEncoder.encode(it.value, "UTF-8") }
            dlResult(api.download("panel_dl.php?k=$kind$q"), r)
            busy = false
        }
    }

    /** Buka file backup .gmb menjadi .sql (butuh password enkripsi). */
    fun panelDecrypt(uri: Uri, password: String) {
        if (busy) return
        busy = true
        viewModelScope.launch {
            val bytes = withContext(Dispatchers.IO) {
                try { getApplication<Application>().contentResolver.openInputStream(uri)?.use { it.readBytes() } } catch (e: Exception) { null }
            }
            if (bytes == null) dialog = DialogInfo("Tidak bisa diproses", "File tidak bisa dibaca.", false)
            else dlResult(api.download("panel_dl.php?k=backup_decrypt", Triple("gmb", "backup.gmb", bytes), mapOf("pw" to password)), null)
            busy = false
        }
    }

    /** Ganti tampilan (Owner/Admin/Reseller/Member) seperti di website. */
    fun switchView(view: String) {
        act("switch_view", JSONObject().put("view", view), emptyList(), "Tampilan diganti", true, "app.php") {
            stack.clear()
            panelStack.clear()
            data.remove("s_overview")
            tab = 0
            refreshHome()
        }
    }

    fun loadNotifs() {
        viewModelScope.launch {
            val ok = gate(api.call("notifications.php")) ?: return@launch
            val list = ArrayList<NotifItem>()
            for (o in ok.json.optJSONArray("items").objs()) {
                list.add(NotifItem(o.optLong("id"), o.optString("title"), o.str("body") ?: "", o.optString("created_at"), o.optInt("is_read") == 1))
            }
            notifs.clear()
            notifs.addAll(list)
            unread = ok.json.optInt("unread")
        }
    }

    fun markAllRead() {
        viewModelScope.launch {
            gate(api.call("notifications.php", JSONObject().put("action", "read_all")))
            loadNotifs()
        }
    }

    private fun handleActResult(r: ApiResult, refresh: List<String>, successTitle: String, showDialog: Boolean, onOk: (JSONObject) -> Unit) {
        when (r) {
            is ApiResult.Ok -> {
                if (showDialog) dialog = DialogInfo(successTitle, r.json.optString("message"), true)
                refresh.forEach { reload(it) }
                refreshHome()
                if (isStaff) sload("overview")
                onOk(r.json)
            }
            is ApiResult.Error -> dialog = DialogInfo("Tidak bisa diproses", r.message, false)
            else -> gate(r)
        }
    }

    /**
     * Kirim aksi ke server (stor, tarik saldo, klaim, ACC, dll).
     * ep = "app.php" (member) atau "staff.php" (staf); refresh = kunci data yang dimuat ulang setelah sukses.
     */
    fun act(
        action: String, body: JSONObject = JSONObject(), refresh: List<String> = emptyList(),
        successTitle: String = "Berhasil", showDialog: Boolean = true, ep: String = "app.php", onOk: (JSONObject) -> Unit = {},
    ) {
        if (busy) return
        busy = true
        viewModelScope.launch {
            handleActResult(api.call("$ep?a=$action", body), refresh, successTitle, showDialog, onOk)
            busy = false
        }
    }

    /** Aksi staf (POST ke staff.php); refresh memakai kunci "s_<nama>". */
    fun sact(
        action: String, body: JSONObject = JSONObject(), refresh: List<String> = emptyList(),
        successTitle: String = "Berhasil", onOk: (JSONObject) -> Unit = {},
    ) = act(action, body, refresh.map { "s_$it" }, successTitle, true, "staff.php", onOk)

    /** Unggah satu foto (foto profil / bukti transfer / foto chat). */
    fun upload(
        ep: String, action: String, fields: Map<String, String>, fileField: String, uri: Uri,
        refresh: List<String> = emptyList(), successTitle: String = "Berhasil", showDialog: Boolean = true, onOk: (JSONObject) -> Unit = {},
    ) {
        if (busy) return
        busy = true
        viewModelScope.launch {
            val bytes = withContext(Dispatchers.IO) {
                try { readImageJpeg(getApplication(), uri, if (fileField == "avatar") 640 else 1600) } catch (e: Exception) { null }
            }
            if (bytes == null) {
                dialog = DialogInfo("Tidak bisa diproses", "Foto tidak bisa dibaca.", false)
            } else {
                handleActResult(api.multipart("$ep?a=$action", fields, fileField, "foto.jpg", "image/jpeg", bytes), refresh, successTitle, showDialog, onOk)
            }
            busy = false
        }
    }

    /* ---------- Live chat ---------- */

    fun chatPoll(staff: Boolean, open: Boolean = false) {
        val st = if (staff) staffChat else memberChat
        val q = if (staff) "chat.php?a=poll&as=staff&thread=$staffThreadId&after=${st.lastId}"
        else "chat.php?a=poll&after=${st.lastId}" + if (open) "&open=1" else ""
        viewModelScope.launch {
            when (val r = api.call(q)) {
                is ApiResult.Ok -> st.apply(r.json)
                is ApiResult.Error -> st.error = if (r.code == "off") "Live chat sedang dimatikan." else r.message
                else -> gate(r)
            }
        }
    }

    private fun chatFields(staff: Boolean, a: String): MutableMap<String, String> {
        val f = mutableMapOf("a" to a)
        if (staff) {
            f["as"] = "staff" // tanpa ini server menganggap permintaan dari sisi member
            f["thread"] = staffThreadId.toString()
        }
        return f
    }

    private fun chatResult(r: ApiResult, staff: Boolean) {
        when (r) {
            is ApiResult.Ok -> chatPoll(staff, true)
            is ApiResult.Error -> dialog = DialogInfo("Tidak bisa diproses", r.message, false)
            else -> gate(r)
        }
    }

    fun chatSend(staff: Boolean, text: String) {
        viewModelScope.launch {
            val f = chatFields(staff, "send")
            f["body"] = text
            chatResult(api.form("chat.php", f), staff)
        }
    }

    /** True selama foto / pesan suara sedang diunggah (untuk indikator di layar chat). */
    var chatUploading by mutableStateOf(false)
        private set

    fun chatImage(staff: Boolean, uri: Uri) {
        viewModelScope.launch {
            val bytes = withContext(Dispatchers.IO) { try { readImageJpeg(getApplication(), uri, 1280) } catch (e: Exception) { null } }
            if (bytes == null) {
                dialog = DialogInfo("Tidak bisa diproses", "Foto tidak bisa dibaca.", false)
                return@launch
            }
            val f = chatFields(staff, "upload")
            f["kind"] = "image"
            chatUploading = true
            try {
                chatResult(api.multipart("chat.php", f, "file", "foto.jpg", "image/jpeg", bytes), staff)
            } finally {
                chatUploading = false
            }
        }
    }

    /** Kirim pesan suara (VN) hasil rekaman: berkas .m4a + durasi dalam detik, sama dengan fitur VN di website. */
    fun chatVoice(staff: Boolean, bytes: ByteArray, durSec: Int) {
        viewModelScope.launch {
            val f = chatFields(staff, "upload")
            f["kind"] = "audio"
            f["dur"] = durSec.toString()
            chatUploading = true
            try {
                chatResult(api.multipart("chat.php", f, "file", "vn.m4a", "audio/mp4", bytes), staff)
            } finally {
                chatUploading = false
            }
        }
    }

    private var lastTypingAt = 0L

    /** Beri tahu lawan bicara bahwa kita sedang mengetik (dibatasi sekali tiap 3 detik). */
    fun chatTyping(staff: Boolean) {
        val now = SystemClock.elapsedRealtime()
        if (now - lastTypingAt < 3000) return
        lastTypingAt = now
        viewModelScope.launch { api.form("chat.php", chatFields(staff, "typing")) }
    }

    /** Unduh pesan suara ke cache (butuh login) supaya bisa diputar, digeser, dan dipercepat. Null bila gagal. */
    suspend fun chatAudioFile(msgId: Long): File? {
        val dir = File(getApplication<Application>().cacheDir, "vn").apply { mkdirs() }
        val f = File(dir, "m$msgId.audio")
        if (f.exists() && f.length() > 0) return f
        return when (val r = api.download("staff.php?a=chat_file&m=$msgId")) {
            is DlResult.File -> withContext(Dispatchers.IO) {
                try { f.writeBytes(r.bytes); f } catch (e: Exception) { null }
            }
            is DlResult.Fail -> null
        }
    }

    fun chatEnd() {
        viewModelScope.launch { chatResult(api.form("chat.php", chatFields(false, "end")), false) }
    }

    fun loadThreads() = load("threads", "", "chat.php", "s_threads")

    fun staffClaim(id: Int, openAfter: Boolean) {
        viewModelScope.launch {
            when (val r = api.form("chat.php", mapOf("a" to "claim", "thread" to id.toString()))) {
                is ApiResult.Ok -> {
                    loadThreads()
                    sload("overview")
                    if (openAfter) openChatRoom(id)
                }
                is ApiResult.Error -> dialog = DialogInfo("Tidak bisa diproses", r.message, false)
                else -> gate(r)
            }
        }
    }

    /** a = "release" (kembalikan ke antrean) atau "close" (akhiri). Setelah berhasil kembali ke daftar chat. */
    fun staffRoomAction(a: String) {
        viewModelScope.launch {
            when (val r = api.form("chat.php", chatFields(true, a))) {
                is ApiResult.Ok -> {
                    back()
                    loadThreads()
                    sload("overview")
                }
                is ApiResult.Error -> dialog = DialogInfo("Tidak bisa diproses", r.message, false)
                else -> gate(r)
            }
        }
    }

    private fun registerPush() {
        try {
            FirebaseMessaging.getInstance().token.addOnSuccessListener { t ->
                store.fcmToken = t
                viewModelScope.launch { api.call("push_token.php", JSONObject().put("fcm_token", t)) }
            }
        } catch (e: Exception) {
            // Firebase belum siap: aplikasi tetap jalan tanpa push.
        }
    }
}
