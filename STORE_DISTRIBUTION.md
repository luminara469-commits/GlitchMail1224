# Panduan Distribusi Store (App Store, TestFlight & Google Play)
**UNIVERSAL MOBILE APP FACTORY — BY: FAIZ_FAHMI_ID**

Panduan langkah demi langkah untuk mendistribusikan aplikasi **Glitch Mail** (`com.glitchmods.glitchmail`) ke jalur resmi Apple App Store / TestFlight dan Google Play Store.

---

## 1. Distribusi Apple iOS (TestFlight & App Store Connect)

### Prasyarat
- Akun **Apple Developer Program** aktif.
- Mac dengan **Xcode 15+** dan **Transporter** (opsional).
- Record App di **App Store Connect** dengan Bundle ID `com.glitchmods.glitchmail`.

### Langkah Unggah dari `GlitchMail.xcarchive.zip`
1. Unduh artefak **`DOWNLOAD-IOS-DISTRIBUTION`** dari tab **GitHub Actions**.
2. Ekstrak berkas `DOWNLOAD/04_IOS_ARCHIVE/GlitchMail.xcarchive.zip`.
3. Buka `GlitchMail.xcarchive` menggunakan Xcode (*Window > Organizer* atau klik dua kali).
4. Klik **Validate App** terlebih dahulu untuk memeriksa `Info.plist`, ikon `1024x1024`, dan deskripsi izin privasi:
   - `NSCameraUsageDescription`
   - `NSPhotoLibraryUsageDescription`
   - `NSDocumentsFolderUsageDescription`
5. Klik **Distribute App > App Store Connect > Upload**.
6. Setelah pemrosesan selesai di App Store Connect, distribusikan ke **TestFlight** (Internal/External Testing) atau ajukan **App Review**.

### Catatan Fitur iOS Khusus Review
- **Deep Link Google OAuth:** Pastikan domain redirect server backend mendukung callback `glitchmail://google?ticket=...` yang terdaftar pada `CFBundleURLSchemes` di `iosApp/GlitchMail/Info.plist`.
- **APNs Push Notification:** Aktifkan kapabilitas *Push Notifications* pada target `GlitchMail` di Apple Developer Portal jika mengaktifkan notifikasi push jarak jauh.

---

## 2. Distribusi Android (APK / AAB)

- Application ID: `com.glitchmods.glitchmail`
- Versi Rilis: `3.0` (`versionCode = 3`)
- Perintah build lokal:
  - Debug APK: `./gradlew assembleDebug`
  - Release AAB (Play Store): `./gradlew bundleRelease`
