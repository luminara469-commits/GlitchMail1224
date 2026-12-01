# Panduan Penandatanganan (Code Signing) Apple iOS — Glitch Mail
**UNIVERSAL MOBILE APP FACTORY — BY: FAIZ_FAHMI_ID**

Dokumen ini menjelaskan metode penandatanganan berkas iOS pada pipeline CI/CD serta cara menandatangani ulang untuk distribusi perangkat nyata maupun App Store Connect.

---

## 1. Mode Cloud CI/CD (Tanpa Sertifikat Berbayar)

Pipeline `.github/workflows/build-ios.yml` dan `scripts/build_ios.sh` dirancang untuk berjalan sukses di runner `macos-latest` tanpa memerlukan akun Apple Developer Program ($99/tahun) dengan parameter berikut:

```text
CODE_SIGN_IDENTITY="-"
CODE_SIGNING_REQUIRED=NO
CODE_SIGNING_ALLOWED=YES
AD_HOC_CODE_SIGNING_ALLOWED=YES
```

Hasil keluaran dari mode ini:
- `DOWNLOAD/03_IOS_IPA/GlitchMail.ipa` (Ad-Hoc signed untuk sideloading / re-signing).
- `DOWNLOAD/04_IOS_ARCHIVE/GlitchMail.xcarchive.zip` (Arsip master untuk Xcode Organizer / TestFlight / App Store).

---

## 2. Pemasangan IPA via Sideloading (Perangkat Uji)

1. **Sideloadly (Windows / macOS):**
   - Hubungkan iPhone/iPad ke PC/Mac.
   - Buka Sideloadly dan muat `GlitchMail.ipa`.
   - Masukkan Apple ID gratis Anda untuk melakukan *personal team signing*.
   - Setelah terpasang, aktifkan kepercayaan sertifikat di **Settings > General > VPN & Device Management**.
2. **AltStore / SideStore:**
   - Impor `GlitchMail.ipa` langsung dari aplikasi Files di perangkat iOS.
3. **TrollStore (Perangkat kompatibel):**
   - Pasang `GlitchMail.ipa` secara permanen tanpa batas masa berlaku 7 hari.

---

## 3. Re-Signing dengan Sertifikat Apple Developer Resmi (macOS)

Jika Anda memiliki sertifikat distribusi resmi (`.p12`) dan Provisioning Profile (`.mobileprovision`):

1. Ekstrak `GlitchMail.xcarchive.zip`.
2. Buka `GlitchMail.xcarchive` di **Xcode Organizer** (`open build_ios/GlitchMail.xcarchive`).
3. Klik **Distribute App** dan pilih metode distribusi:
   - **App Store Connect** (Upload ke TestFlight & App Store).
   - **Ad Hoc** (Distribusi terbatas ke UDID terdaftar).
   - **Enterprise** (Distribusi internal organisasi).
4. Pilih Development Team dan Signing Certificate Anda, lalu ekspor `.ipa` bertanda tangan resmi.

---

## 4. Konfigurasi `ExportOptions.plist`

Berkas `iosApp/ExportOptions.plist` sudah dikonfigurasi dengan mode `ad-hoc`, `signingStyle = manual`, dan `stripSwiftSymbols = true` untuk kompatibilitas ekspor `xcodebuild`. Jika ingin mengekspor langsung ke App Store via CLI dengan akun tim berbayar, tambahkan `teamID` dan ubah `method` menjadi `app-store-connect`.
