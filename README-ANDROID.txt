=== VERSI 3.3.1 (versionCode 11) — MELENGKAPI KEKURANGAN DARI DISKUSI-03 ===
- Review & Withdraw: Owner kini bisa hapus riwayat (centang lalu "Hapus terpilih", atau "Hapus semua" per cakupan). Sama seperti website; saldo member tidak berubah.
- Pengguna: tanda risiko (Aman/Waspada/Bahaya + alasannya), "Perangkat sama / IP daftar sama", Root, 2FA, email belum verifikasi;
  filter baru Terduga ganda / Berisiko / Diblokir; tombol Catatan member; Owner root bisa mengatur "Boleh ganti tampilan ke".
- Log Aktivitas: filter jenis aksi + halaman (50 log per halaman), sama seperti website.
- Daftar Review & Withdraw kini sampai 300 baris; angka di tab Withdraw dihitung dari seluruh data (bukan hanya baris yang dimuat).
- WAJIB: unggah juga website v3.3.1 (file api/_staff.php berubah). Tanpa itu fitur baru tidak muncul.
- Kode belum pernah dikompilasi di lingkungan pembuatnya; kalau ada error build kecil, kirim pesan error dari tab Build.

=== VERSI 3.3.0 (versionCode 10) — PANEL STAF/OWNER LENGKAP, NATIVE ===
- Semua 27 menu staf website + Ekspor CSV kini ada di aplikasi, digambar NATIVE (Jetpack Compose), BUKAN WebView.
  Isi, aturan, dan hak akses datang dari server (api/panel.php), jadi selalu sama dengan website.
- Menu baru: Keamanan (2FA, perangkat, sesi aplikasi), Maintenance, Maint. Chat, Pengaturan, Papan Kendali,
  Laporan Telegram, Laporan, Pengawasan, Audit Saldo, Penyimpanan, Hadiah, Promo, Kelola FAQ, Kelola Rules,
  Backup, Aplikasi Android, Email & Kode, Izin Tampilan, Ekspor CSV, Catatan member (dari Review).
- Ganti Tampilan (Owner/Admin/Reseller/Member), Mode gelap (Tema), Popup sambutan referral.
- Unduhan (CSV, Excel, backup) disimpan lewat pemilih Simpan/Bagikan Android (FileProvider).
- WAJIB: unggah juga website v3.3.0 (folder api/ berisi panel.php, panel_dl.php, _panel.php, _panel2.php).
- Setelah rilis: naikkan "Versi minimum" di menu Aplikasi Android hanya bila ingin memaksa update.
- Kode belum pernah dikompilasi di lingkungan pembuatnya; kalau ada error build kecil, kirim pesan error dari tab Build.

GLITCH MAIL — APLIKASI ANDROID (TAHAP 1-3 + LOGIN GOOGLE) — versi 3.3.0
======================================================================
Aplikasi native (Kotlin + Jetpack Compose), BUKAN WebView. Semua data langsung dari database website lewat API.

SEBELUM BUILD (wajib)
1. Upload dulu ZIP WEBSITE ke hosting; pastikan menu Owner > "Aplikasi Android" terbuka dan
   https://domainmu/api/app_status.php menampilkan JSON "ok":true.
2. Buat project Firebase gratis (console.firebase.google.com), tambah app Android dengan package
   com.glitchmods.glitchmail, unduh google-services.json, taruh di:  app/google-services.json
3. Edit app/src/main/java/com/glitchmods/glitchmail/Config.kt -> BASE_URL = alamat websitemu (https, akhiri "/").
4. Buka folder ini di Android Studio, tunggu Gradle sync selesai, tekan Run (segitiga hijau).
   APK untuk dibagikan: Build > Build Bundle(s) / APK(s) > Build APK(s).

LOGIN GOOGLE (opsional, tombol muncul otomatis): langsung di aplikasi (butuh client Android + SHA-1) dengan cadangan lewat browser. Lihat README_GOOGLE_ANDROID.txt di zip website.

MEMBER: Beranda, Stor Gmail (satuan/massal), Riwayat (+banding, bukti transfer), Dompet (+tarik saldo), Referral,
  Leaderboard, Harga, Rules, FAQ, Misi & Streak, Tarik Terjadwal, Verifikasi Email, Telegram, Notifikasi,
  Live Chat (teks + foto, antrean), ganti foto profil.
STAF (Owner/Admin/Reseller, ikon perisai di bar atas): ACC/tolak setoran, withdraw, live chat staf, banding,
  pengguna, pengumuman, daftar hitam, log aktivitas, statistik. Menu mengikuti Izin Tampilan di website.

CATATAN JUJUR: kode ditulis tanpa bisa dikompilasi/dijalankan di lingkungan saya; kemungkinan ada beberapa error kecil
saat build pertama. Kirim pesan errornya (tab "Build" di Android Studio) untuk saya perbaiki.

LAYAR MASUK (v3.2.0) — sama seperti website, semua di dalam aplikasi lewat API:
  Masuk (email+password, 2FA staf), Masuk/Daftar dengan Google (lewat browser, diatur dari website), Daftar akun baru
  (+ kode referral opsional, + verifikasi email 6 digit bila diaktifkan di website), Lupa password (kode 6 digit ke email).
  Endpoint baru di website: api/register.php, api/register_verify.php, api/forgot.php (sudah ada di ZIP website).
  Email dikirim lewat pengaturan email/SMTP website yang sama.
