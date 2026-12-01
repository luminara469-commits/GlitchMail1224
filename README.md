# Glitch Mail — Android (Kotlin/Compose) & Apple iOS (SwiftUI)
**UNIVERSAL MOBILE APP FACTORY — BY: FAIZ_FAHMI_ID**

Repositori resmi **Glitch Mail** lintas platform (Android Kotlin Jetpack Compose & Apple iOS SwiftUI Native) lengkap dengan pipeline cloud GitHub Actions untuk menghasilkan artefak distribusi iOS (`.ipa` dan `.xcarchive.zip`).

---

## Identitas Aplikasi

- **Nama Aplikasi:** Glitch Mail
- **Bundle ID / Application ID:** `com.glitchmods.glitchmail`
- **Versi Rilis:** `3.0` (Build `3`)
- **Deep Link Scheme:** `glitchmail://google?ticket=...`
- **Minimum OS:** Android 8.0+ / Apple iOS 16.0+

---

## Fitur Utama (Sinkron Android & iOS)

1. **Autentikasi & Keamanan Akun:** Login Email/Password, Registrasi, Lupa Password, Google OAuth (`ASWebAuthenticationSession` + URL Scheme `glitchmail://`), Two-Factor Authentication (2FA), Verifikasi Email, dan integrasi Telegram.
2. **Operasional Member:** Dashboard ringkasan saldo/stor, Setor Gmail & Bulk Stor (`.gmb` export/import), Riwayat Stor, Dompet & Penarikan (Auto-Withdraw / Manual), Referral, Leaderboard & Podium, Daftar Harga, Aturan, FAQ, Misi, Notifikasi, dan Live Chat (teks, gambar, audio).
3. **Operasional Staff / Owner:** Staff Hub, Review Setoran, Proses Withdraw, Banding (Appeals), Manajemen Pengguna, Pengumuman, Blacklist, Audit Log, Statistik, Live Chat Staff, serta Dynamic Native Panel (`api/panel.php`).
4. **Tema & Penyimpanan Aman:** Mode Terang/Gelap/Sistem dengan palet warna identik (`GM.Brand #2563EB` / `#4F8CFF`), penyimpanan token terenkripsi via Keychain iOS (`Security.framework`).

---

## Struktur Repositori

- `app/` — Sumber Android Kotlin & Jetpack Compose.
- `iosApp/` — Modul Apple iOS Native (`GlitchMail.xcodeproj`, `GlitchMailApp.swift`, `ContentView.swift`, `Info.plist`, `Assets.xcassets`, `ExportOptions.plist`).
- `scripts/build_ios.sh` — Skrip kompilasi `xcodebuild`, perakitan `.xcarchive`, dan pengemasan `.ipa`.
- `scripts/generate_build_report.sh` — Pembuat laporan status build Markdown (`DOWNLOAD/07_LAPORAN_BUILD_IOS.md`).
- `.github/workflows/build-ios.yml` — Alur CI/CD GitHub Actions pada runner `macos-latest`.

---

## Cara Menjalankan Build iOS di Cloud (GitHub Actions)

1. Push perubahan ke branch `main` atau `master`, atau buka tab **Actions** > **Build Apple iOS (IPA & XCArchive)** > **Run workflow**.
2. Pilih konfigurasi `Release` atau `Debug`.
3. Setelah selesai, unduh artefak **`DOWNLOAD-IOS-DISTRIBUTION`** yang berisi:
   - `DOWNLOAD/03_IOS_IPA/GlitchMail.ipa`
   - `DOWNLOAD/04_IOS_ARCHIVE/GlitchMail.xcarchive.zip`
   - `DOWNLOAD/07_LAPORAN_BUILD_IOS.md`

---

## Panduan Lanjutan

- [SUPERPROMPT_UNIVERSAL_IOS_FACTORY.md](SUPERPROMPT_UNIVERSAL_IOS_FACTORY.md) — Cetak biru arsitektur Android-to-iOS Factory.
- [SIGNING_IOS.md](SIGNING_IOS.md) — Panduan penandatanganan Ad-Hoc, Sideloading, dan sertifikat Apple Developer.
- [STORE_DISTRIBUTION.md](STORE_DISTRIBUTION.md) — Panduan distribusi ke TestFlight, App Store Connect, dan Play Store.
- [BUILD_VERSIONS.md](BUILD_VERSIONS.md) — Catatan versi dan sinkronisasi build Android & iOS.
