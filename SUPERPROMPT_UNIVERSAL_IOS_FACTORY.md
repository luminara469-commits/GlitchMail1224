# SUPERPROMPT UNIVERSAL IOS FACTORY — ANDROID TO IOS NATIVE EXPANSION
**BY: FAIZ_FAHMI_ID**

Cetak biru resmi **UNIVERSAL MOBILE APP FACTORY** untuk mengekspansi proyek Android Kotlin / Jetpack Compose menjadi modul Apple iOS Native (SwiftUI + Xcode Project) beserta pipeline otomatis GitHub Actions menghasilkan artefak `.ipa` dan `.xcarchive.zip`.

---

## 1. Struktur Modul iOS (`iosApp/`)

Setiap proyek hasil ekspansi wajib memiliki struktur berikut:

- `iosApp/<AppName>/<AppName>App.swift` — Entry point `@main struct <AppName>App: App`, deep linking `.onOpenURL`, registrasi notifikasi APNs, dan sinkronisasi tema.
- `iosApp/<AppName>/ContentView.swift` — Porting lengkap UI, state, ViewModel, jaringan API, model data, dan navigasi dari Jetpack Compose ke SwiftUI murni (iOS 16.0+).
- `iosApp/<AppName>/Info.plist` — Bundle Identifier sinkron dengan `applicationId` Android, versi sinkron dengan `versionName` & `versionCode`, URL Scheme, ATS, serta privacy usage descriptions.
- `iosApp/<AppName>/Assets.xcassets/` — Katalog aset lengkap:
  - `Contents.json`
  - `AccentColor.colorset/Contents.json` (sRGB sesuai warna utama aplikasi)
  - `AppIcon.appiconset/Contents.json` & `AppIcon-1024.png` (PNG 1024x1024 tanpa alpha channel).
- `iosApp/ExportOptions.plist` — Konfigurasi ekspor ad-hoc manual untuk `xcodebuild`.
- `iosApp/<AppName>.xcodeproj/project.pbxproj` — Single target iOS 16.0+, Swift 5.0, Ad-Hoc Signing.
- `iosApp/<AppName>.xcodeproj/xcshareddata/xcschemes/<AppName>.xcscheme` — Shared scheme agar terbaca oleh `xcodebuild -list` di runner CI/CD.

---

## 2. Aturan Krusial Zero Runner Breakage

1. **Ad-Hoc Cloud Signing:**
   - `CODE_SIGN_IDENTITY = "-"`
   - `CODE_SIGNING_REQUIRED = NO`
   - `CODE_SIGNING_ALLOWED = YES`
   - `AD_HOC_CODE_SIGNING_ALLOWED = YES`
2. **Asset Catalog Safety:**
   - Wajib menyertakan `ASSETCATALOG_COMPILER_GENERATE_ASSET_SYMBOLS = NO;` pada `project.pbxproj` untuk menghindari konflik simbol `GeneratedAssetSymbols.swift`.
3. **Syntax Safety SwiftUI (iOS 16+):**
   - Gunakan `.navigationBarLeading` dan `.navigationBarTrailing` pada `ToolbarItem` (dilarang `.topBarLeading` / `.topBarTrailing` khusus iOS 17+).
   - Seluruh inisialisasi warna UIColor wajib memakai label eksplisit `Color(uiColor: .secondarySystemBackground)`.
   - Gunakan parameter label titik dua `:` pada inisialisasi struct serta sediakan `init(...)` eksplisit dengan nilai default pada model data.
   - Hindari API iOS 17+ (`@Observable`, `.onChange(of:) { old, new in }`, `.rect(...)` tanpa fallback).
4. **Sinkronisasi Identitas:**
   - Nama tampilan, Bundle ID, `versionName`, dan `versionCode` wajib sama persis dengan `app/build.gradle.kts` dan `strings.xml`.

---

## 3. Pipeline Cloud GitHub Actions & Artefak

- Workflow: `.github/workflows/build-ios.yml` (runner `macos-latest`)
- Skrip Build: `scripts/build_ios.sh`
- Skrip Laporan: `scripts/generate_build_report.sh`
- Output Artefak:
  1. `DOWNLOAD/03_IOS_IPA/<AppName>.ipa`
  2. `DOWNLOAD/04_IOS_ARCHIVE/<AppName>.xcarchive.zip`
  3. `DOWNLOAD/07_LAPORAN_BUILD_IOS.md`

---

## 4. Implementasi pada Proyek Ini (Glitch Mail)

| Properti | Android | Apple iOS (`iosApp/`) |
| :--- | :--- | :--- |
| Nama Aplikasi | `Glitch Mail` | `Glitch Mail` (`GlitchMail`) |
| Package / Bundle ID | `com.glitchmods.glitchmail` | `com.glitchmods.glitchmail` |
| Versi | `3.0` (`versionCode = 3`) | `3.0` (`CFBundleVersion = 3`) |
| URL Scheme | `glitchmail://google` | `glitchmail://google` |
| Backend Endpoint | `https://glitchmods.com/Setoremail/` | `https://glitchmods.com/Setoremail/` |
