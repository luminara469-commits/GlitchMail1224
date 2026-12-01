package com.glitchmods.glitchmail

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.RadioButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

/** Ganti Tampilan (Owner/Admin/Reseller/Member), sama dengan geser tampilan di website. */
@Composable
fun ViewSwitchDialog(vm: AppViewModel, views: List<String>, current: String, onDismiss: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Ganti Tampilan", fontWeight = FontWeight.ExtraBold) },
        text = {
            Column {
                Text("Menu dan fitur mengikuti tampilan yang dipilih, sama seperti di website.", color = GM.Mute, fontSize = 12.sp)
                Spacer(Modifier.height(8.dp))
                views.forEach { v ->
                    Row(
                        Modifier.fillMaxWidth().clickable { onDismiss(); if (v != current) vm.switchView(v) },
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        RadioButton(selected = v == current, onClick = { onDismiss(); if (v != current) vm.switchView(v) })
                        Text(v.replaceFirstChar { it.uppercase() }, color = GM.Ink, fontSize = 15.sp)
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Tutup") } },
    )
}

/** Mode gelap: otomatis (ikut sistem), gelap, atau terang. */
@Composable
fun ThemeDialog(vm: AppViewModel, onDismiss: () -> Unit) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Tema", fontWeight = FontWeight.ExtraBold) },
        text = {
            Column {
                listOf("auto" to "Otomatis (ikut sistem)", "dark" to "Gelap", "light" to "Terang").forEach { (k, l) ->
                    Row(Modifier.fillMaxWidth().clickable { vm.setTheme(k); onDismiss() }, verticalAlignment = Alignment.CenterVertically) {
                        RadioButton(selected = vm.themeMode == k, onClick = { vm.setTheme(k); onDismiss() })
                        Text(l, color = GM.Ink, fontSize = 15.sp)
                    }
                }
            }
        },
        confirmButton = { TextButton(onClick = onDismiss) { Text("Tutup") } },
    )
}

/** Popup sambutan referral setelah member login (sekali per login, seperti website). */
@Composable
fun WelcomeDialog(vm: AppViewModel) {
    val pct = vm.home?.optJSONObject("welcome")?.optInt("percent") ?: 50
    AlertDialog(
        onDismissRequest = { vm.dismissWelcome() },
        title = { Text("Ajak Teman, Dapat Bonus ✨", fontWeight = FontWeight.ExtraBold) },
        text = {
            Text(
                "Bagikan kode referral kamu. Setiap teman yang mendaftar dan setoran pertamanya disetujui, kamu dapat bonus $pct% dari setoran pertamanya langsung ke saldo.",
                color = GM.Ink2, fontSize = 14.sp,
            )
        },
        confirmButton = { TextButton(onClick = { vm.dismissWelcome(); vm.open(Route.Referral) }) { Text("Lihat Referral", color = GM.Brand, fontWeight = FontWeight.Bold) } },
        dismissButton = { TextButton(onClick = { vm.dismissWelcome() }) { Text("Nanti") } },
    )
}
