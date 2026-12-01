# Riwayat Versi & Sinkronisasi Build (Android & iOS)
**UNIVERSAL MOBILE APP FACTORY — BY: FAIZ_FAHMI_ID**

Dokumen ini mencatat sinkronisasi identitas, versi, dan artefak rilis antara platform **Android** dan **Apple iOS** untuk aplikasi **Glitch Mail**.

---

## Matriks Identitas Lintas Platform

| Parameter | Android (`app/build.gradle.kts`) | Apple iOS (`iosApp/GlitchMail`) |
| :--- | :--- | :--- |
| Display Name | `Glitch Mail` | `Glitch Mail` |
| Identifier | `com.glitchmods.glitchmail` | `com.glitchmods.glitchmail` |
| Marketing Version | `3.0` (`versionName`) | `3.0` (`CFBundleShortVersionString`) |
| Build Number | `3` (`versionCode`) | `3` (`CFBundleVersion`) |
| Min SDK / OS | Android SDK (`minSdk` proyek) | `iOS 16.0` |
| Deep Link Scheme | `glitchmail://google` | `glitchmail://google` |
| API Base URL | `https://glitchmods.com/Setoremail/` | `https://glitchmods.com/Setoremail/` |

---

## Log Rilis

### v3.0 (Build 3) — Ekspansi Apple iOS Native & Cloud Build System
- **iOS Native Module (`iosApp/`):**
  - Porting menyeluruh antarmuka & logika bisnis dari Android Kotlin/Jetpack Compose ke SwiftUI (iOS 16.0+) tanpa dependensi eksternal pihak ketiga.
  - Implementasi penyimpanan token aman berbasis Apple Keychain (`Security.framework`).
  - Dukungan Google OAuth (`ASWebAuthenticationSession`), Live Chat (teks, gambar, audio via `AVFoundation`), `.gmb` import/export, Staff Hub, dan Dynamic Native Panel (`api/panel.php`).
  - Ikon universal `1024x1024` (`AppIcon-1024.png`) dan warna aksen sRGB (`AccentColor`).
- **Cloud Automation (`.github/workflows/build-ios.yml` & `scripts/`):**
  - Pipeline resmi `macos-latest` menghasilkan `DOWNLOAD/03_IOS_IPA/GlitchMail.ipa`, `DOWNLOAD/04_IOS_ARCHIVE/GlitchMail.xcarchive.zip`, dan `DOWNLOAD/07_LAPORAN_BUILD_IOS.md`.
- **Oleh:** `FAIZ_FAHMI_ID`.
