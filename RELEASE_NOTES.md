# Release Notes — IsyaratKita

## Release Information

- Application: IsyaratKita (aplikasi pembelajaran BISINDO)
- Release: Release Candidate 1 (RC1)
- Version: 1.0.0+3
- Package: `com.isyaratkita.isyarat_kita`
- Target SDK: Android API 36 (compileSdk 36)
- Build date: 17 Desember 2026
- Framework: Flutter 3.47.5 (stable), Dart 3.13.4

## Artefak Release

| Berkas | Ukuran | SHA-256 |
|---|---:|---|
| `app-release.apk` | 65,3 MB | `5B08F80B6F80022623B412C5647DB0493C67C3073AED49D4AEB8C77E24359BBA` |
| `app-release.aab` | 67,0 MB | `65010E6D48F51725FA853572AB396362424E48190B704A55029FB51D606F6ADB` |

Kunci penandatanganan: RSA 2048-bit (1 signer). Verifikasi `apksigner verify` pada APK: skema v2 `true`, skema v1 dan v3 `false`. Verifikasi `jarsigner -verify` pada AAB: `jar verified`. Bukti: `docs/phase4/bukti/P4-25-signature.png`, `docs/phase4/bukti/hash-sha256.txt`, `docs/phase4/bukti/build-apk.txt`, `docs/phase4/bukti/build-aab.txt`. Keystore dan `key.properties` tidak disimpan di repository.

## Fitur

| Area | Keterangan |
|---|---|
| Autentikasi | Daftar dan login (Firebase Authentication), lupa kata sandi dengan tautan reset ke email (pesan netral agar tidak membocorkan email terdaftar), konfirmasi kata sandi, kata sandi minimal 6 karakter berisi huruf dan angka |
| Profil | Edit nama pengguna |
| Modul dan kuis | Daftar modul terbit, materi, kuis, nilai tersimpan per pengguna. Progres hanya menghitung modul yang sudah terbit |
| Kamus | Kamus BISINDO huruf A sampai Z dan kosakata, pencarian, video aset untuk huruf J, R, Y. Aset kamus yang dikelola admin tersimpan di Firestore dan tersinkron ke pengguna |
| Offline | Cache Firestore aktif. Hasil kuis tetap tampil dengan pesan koneksi bila penyimpanan nilai melebihi 3 detik. Pesan khusus saat materi atau soal belum tersedia offline |
| Admin | Dashboard, kelola modul (tambah, ubah, hapus, terbit/draft), materi dan soal dengan validasi, kelola aset kamus (maksimal 300 KB), halaman akun |
| Keamanan | `firestore.rules` disimpan di repository dan dihubungkan melalui `firebase.json` |

## Perbaikan pada Phase 4

### Arsitektur dan kualitas kode

- Refactor ke arsitektur View, ViewModel, Repository (Provider): 11 model, 9 repository, 13 ViewModel.
- Akses Firebase hanya di lapisan repository, `main.dart`, dan `migrasi_modul_service.dart`. UI, ViewModel, dan model tidak mengimpor Firebase.
- Migrasi ke paket `material_ui`. Kode lama (`data.dart`, `screens/quiz.dart`, service lama) dihapus.
- `flutter analyze`: No issues found.

### Pengujian dan defect

- 75 tes unit dan widget lulus. Code coverage 30,86% (1493 dari 4838 baris).
- 5 skenario integration test lulus di Samsung SM A525F (Android 14): login, empat tab, alur kuis dan simpan nilai, edit nama, logout.
- Functional testing manual 19 dari 19 skenario lulus (10 user, 6 admin, 3 negatif).
- Defect yang ditangani: D-01 email admin kosong di halaman Akun, D-02 selector integration test salah sasaran, D-03 sisi admin belum punya tes otomatis. Rincian di `HASIL.md`.

### Accessibility

- Accessibility Scanner: 29 saran menjadi 13 setelah perbaikan kontras placeholder (3,80 menjadi 4,69), tombol navigasi bawah 46dp menjadi 48dp, dan tombol kembali 44dp menjadi 48dp.
- TalkBack membaca ikon lihat kata sandi dan status terpilih pada jawaban kuis.

### Performance

- Pengukuran DevTools (build profile) pada alur Kamus, modul, dan kuis: 59 sampai 60 FPS rata-rata dalam tiga rekaman. Frame jank sesekali muncul dengan waktu raster 17,5 sampai 22,7 ms pada frame yang diperiksa. Tidak ada optimasi performa pada rilis ini.

### Security

- Rules aktif identik dengan `firestore.rules`. 12 skenario di Rules Playground dijalankan, rincian di `SECURITY.md`.
- `allowBackup` dan `usesCleartextTraffic` bernilai `false`.
- Tidak ada kata sandi atau secret server di kode. File signing tidak terlacak Git.

## Known Limitations

- Nilai kuis dihitung di sisi klien, sehingga pengguna yang login dapat mengirim nilai ke progresnya sendiri tanpa mengerjakan kuis. Risiko diterima untuk RC1.
- Layar admin diuji manual, belum ada tes otomatis. Integration test memakai Firestore dan auth palsu.
- Code coverage 30,86%.
- Pada ukuran font maksimum, sebagian teks terpotong (judul kartu modul di Beranda dan label "Kuis BISINDO" di header kuis). Tidak ada overflow.
- 13 saran target sentuh di Kamus (kolom cari dan tombol huruf) belum diperbaiki.
- Beberapa dependency tidak pada versi terbaru (versi mayor `google_fonts`, `package_info_plus`, `flutter_lints`). Upgrade ditunda.
- Pengujian dilakukan pada perangkat terbatas. Aplikasi hanya Android.