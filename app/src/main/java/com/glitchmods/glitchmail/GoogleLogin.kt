package com.glitchmods.glitchmail

import android.app.Activity
import androidx.credentials.CredentialManager
import androidx.credentials.CustomCredential
import androidx.credentials.GetCredentialRequest
import com.google.android.libraries.identity.googleid.GetSignInWithGoogleOption
import com.google.android.libraries.identity.googleid.GoogleIdTokenCredential
import com.google.android.libraries.identity.googleid.GoogleIdTokenParsingException

/** Masuk dengan Google langsung di HP (Credential Manager, tanpa browser). Mengembalikan ID token Google. */
object GoogleLogin {
    suspend fun idToken(activity: Activity, webClientId: String): String? {
        val request = GetCredentialRequest.Builder()
            .addCredentialOption(GetSignInWithGoogleOption.Builder(webClientId).build())
            .build()
        val cred = CredentialManager.create(activity).getCredential(activity, request).credential
        if (cred !is CustomCredential || cred.type != GoogleIdTokenCredential.TYPE_GOOGLE_ID_TOKEN_CREDENTIAL) return null
        return try {
            GoogleIdTokenCredential.createFrom(cred.data).idToken
        } catch (e: GoogleIdTokenParsingException) {
            null
        }
    }
}
