=== VERSI 3.4.2 (versionCode 17) — RULES RAPI, SAMA DENGAN WEBSITE ===
- Halaman Rules native: header ikon + judul, ikon tiap bagian, bullet berwarna, teks **tebal**, tanpa bullet kosong.
- Disarankan unggah website v3.4.2 (api/_member.php mengirim ikon & teks tebal); tanpa itu Rules tetap tampil rapi tapi tanpa tebal/ikon khusus.
- File diubah: ReferralExplore.kt, build.gradle.kts. Kode belum dikompilasi di lingkungan pembuatnya.

=== VERSI 3.4.1 (versionCode 16) — PILIHAN BANK BERUPA DROPDOWN ===
- Tarik Saldo dan Tarik Terjadwal: pilihan bank / e-wallet kini dropdown (kotak berlabel, panah berputar, daftar menurun, centang di pilihan aktif),
  bukan lagi deretan chip. Daftar tetap diambil dari server (Pengaturan > metode tarik), jadi selalu sama dengan website.
- Komponen baru GDropdown di Ui.kt; diubah: HistoryWallet.kt, MoreScreens.kt, build.gradle.kts. Tidak ada perubahan API/website.

=== VERSI 3.4.0 (versionCode 15) — TAMPILAN & ANIMASI BARU ===
- Layar loading masuk baru (IntroSplash): logo memantul + cincin berputar, partikel naik, judul muncul huruf demi huruf, bar bergerak.
  Tampil minimal ~1,7 detik, lalu memudar ke layar tujuan. Muncul lagi tiap aplikasi memuat ulang dari server ("Coba lagi").
- Layar masuk/daftar/lupa password: latar "aurora" yang bergerak pelan + logo melayang; pesan error login bergoyang.
- Semua tombol utama (GButton): gradasi, kilau melintas, memantul saat ditekan, getar halus, spinner saat teks "Memproses...".
- Semua elemen yang bisa diketuk (pressable): mengecil + redup + getar halus. Kolom isian membesar tipis saat difokus.
- Transisi halaman dalam: geser + zoom + pudar. Pindah tab: geser sesuai arah. Bar bawah: ikon memantul + pil latar; tombol Stor
  miring saat aktif dan pesawat kertasnya "terbang" berkala. Lonceng bergoyang bila ada notifikasi belum dibaca.
- Dialog hasil: muncul membesar; sukses = cincin + percikan; gagal = ikon bergoyang. Skeleton shimmer kini mengikuti mode gelap.
- Daftar/kartu muncul dengan pegas (lebih hidup). Ikon Tile muncul memantul.
- Android 12+: warna splash sistem disamakan dengan layar intro (values-v31/themes.xml).
- File baru: Motion.kt. File diubah: Ui.kt, Screens.kt, AuthScreens.kt, build.gradle.kts, res/values-v31/themes.xml.
- Tidak ada perubahan API: boleh dipasang tanpa menunggu website, tapi disarankan unggah website v3.4.0 agar tampilannya serasi.
- Kode belum pernah dikompilasi di lingkungan pembuatnya; kalau ada error build kecil, kirim pesan error dari tab Build.

=== VERSI 3.3.4 (versionCode 14) — PENGETATAN BERBASIS HWID ===
- Aplikasi sudah mengirim HWID (ANDROID_ID yang di-hash) sejak 3.3.3; versi ini hanya menaikkan nomor versi.
  Semua aturan HWID baru ada di website v3.3.4 (tabel user_hwid, batas akun per HP, bonus ditolak bila HWID sama).
- WAJIB: unggah website v3.3.4. Lihat CATATAN-v3_3_4.txt.
- Kode belum pernah dikompilasi di lingkungan pembuatnya; kalau ada error build kecil, kirim pesan error dari tab Build.

=== VERSI 3.3.3 (versionCode 13) — ANTI-CURANG REFERRAL ===
- Aplikasi kini mengirim ID perangkat tetap ke server (dari ANDROID_ID yang di-hash), jadi akun ganda di HP yang sama terdeteksi.
  Sebelumnya pendaftaran lewat aplikasi selalu dianggap perangkat baru karena aplikasi tidak punya cookie.
- Bonus referral ditolak bila pengundang dan teman memakai IP yang sama (aturan baru ada di website v3.3.3).
- WAJIB: unggah website v3.3.3 (lib.php, layout.php, referral.php, schema.php, settings.php, api/*). Lihat CATATAN-v3_3_3.txt.
- Kode belum pernah dikompilasi di lingkungan pembuatnya; kalau ada error build kecil, kirim pesan error dari tab Build.

=== VERSI 3.3.2 (versionCode 12) — MELENGKAPI SISI MEMBER ===
- Beranda: kartu "Saldo referral" + "x dari y teman sudah bonus" + tombol Lihat Referral (sama dengan website).
- Referral: "Kartu bagikan" (gambar undangan), tombol WhatsApp, Telegram, Bagikan gambar, dan Unduh gambar (simpan ke galeri).
- Live Chat member: tombol melayang di semua halaman (seperti di website), abu-abu saat chat maintenance.
- Daftar Review & Withdraw kini sampai 500 baris (sama dengan website).
- WAJIB: unggah juga website v3.3.2 (file api/_member.php dan api/_staff.php berubah).
- Kode belum pernah dikompilasi di lingkungan pembuatnya; kalau ada error build kecil, kirim pesan error dari tab Build.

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

[v3.5.0] Referral disamakan dengan website + animasi mewah. Lihat DISKUSI-08. Perlu unggah website v3.5.0 (hanya front-end).
[v3.5.1] Popup referral berrobot setelah login (semua peran), sama dengan website. Lihat DISKUSI-09. Pasang website v3.5.1 juga (perbaikan badge menu).
[v3.6.0] Tampilan premium/mewah. Lihat DISKUSI-10. Hanya tampilan, tidak perlu update website.
[v3.6.1] Layar maintenance sama dengan website + hitung mundur. Lihat DISKUSI-11. Tidak perlu update website.
[v3.6.2] Maintenance Live Chat dengan hitung mundur (perlu website v3.6.2: api/chat.php). Lihat DISKUSI-12.
