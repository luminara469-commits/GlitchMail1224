package com.glitchmods.glitchmail

import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import org.json.JSONObject

class PushService : FirebaseMessagingService() {
    override fun onNewToken(token: String) {
        val st = Store(this)
        st.fcmToken = token
        if (st.token != null) {
            CoroutineScope(Dispatchers.IO).launch { Api(st).call("push_token.php", JSONObject().put("fcm_token", token)) }
        }
    }

    // Dipanggil saat app terbuka. Saat app tertutup, sistem Android menampilkan notifikasi sendiri.
    override fun onMessageReceived(m: RemoteMessage) {
        val title = m.notification?.title ?: m.data["title"] ?: "Glitch Mail"
        val body = m.notification?.body ?: m.data["body"] ?: ""
        Notifs.show(this, title, body, m.data["url"] ?: "")
    }
}
