# Release Notes — IsyaratKita

## Release Information

- Application: IsyaratKita
- Release: Final Release Candidate
- Version: `[isi: versi build terakhir]`
- Target SDK: Android API 36
- Release date: `[isi: tanggal build terakhir]`

## Improvements

### Fitur dan Perbaikan Fungsional

| Area | Keterangan |
|---|---|
| Autentikasi | Lupa kata sandi dengan tautan reset ke email (pesan netral agar tidak membocorkan email terdaftar), konfirmasi kata sandi, aturan kata sandi minimal 6 karakter berisi huruf dan angka |
| Profil | Edit nama pengguna |
| Offline | Cache Firestore diaktifkan, hasil kuis tetap tampil dengan pesan koneksi bila penyimpanan nilai melebihi 3 detik, pesan khusus saat materi atau soal belum tersedia offline |
| Progres | Progres belajar hanya menghitung modul yang sudah terbit |
| Login | Pesan khusus saat tidak ada koneksi internet atau terlalu banyak percobaan |
| Kamus | Asset kamus yang dikelola admin tersimpan di Firestore dan tersinkron ke pengguna |
| Video | Video YouTube tertanam dan video aset bawaan |
| Antarmuka | Redesign antarmuka pengguna dan admin dengan tema warna yang seragam, dashboard admin menampilkan peringatan hanya bila ada modul tanpa soal |
| Keamanan | `firestore.rules` disimpan di repository dan dihubungkan melalui `firebase.json` |

### Code Quality

- Pemisahan pengambilan data kuis ke QuizService.
- Peningkatan struktur kode dan testability.
- Penggunaan kembali instance stream Firestore.
- Pengurangan pembuatan objek RegExp secara berulang.

### Accessibility

- Peningkatan kontras hint pada input field.
- Peningkatan target sentuh tombol.
- Penambahan tooltip pada tombol profil.
- Temuan Accessibility Scanner berkurang dari 7 menjadi 0 berdasarkan laporan penguji.

### Performance

- Average FPS tetap stabil pada 60 FPS.
- Build time pada frame sampel berkurang dari 0,5 ms menjadi 0,2 ms.
- Paint time pada frame sampel berkurang dari 1,0 ms menjadi 0,3 ms.
- Raster time pada frame sampel berkurang dari 21,8 ms menjadi 19,0 ms.

### Security

- Firestore role-based authorization.
- Pembatasan akses data berdasarkan UID.
- Android backup protection.
- Cleartext traffic protection.
- Credential dan dependency review.
- Release signing menggunakan RSA 2048-bit.

## Testing Summary

- Automated testing: 26 tes unit dan widget lulus.
- Integration testing: 1 test (navigasi tab) lulus pada perangkat Android, dijalankan dengan flutter test integration_test.
- Code coverage baseline: 35,16% (pengukuran Phase 4).
- Firestore authorization: 6 skenario PASS pada Phase 4, skenario untuk rules terbaru tercantum pada SECURITY.md.
- Functional testing: skenario dan acceptance criteria tercantum pada FUNCTIONAL_TESTING.md.
- Pengujian offline pada HP Android: materi, kuis, dan kamus tetap dapat dibuka setelah pernah dimuat, dan pesan koneksi tampil sesuai rancangan.
- Accessibility retesting: tidak ada saran berdasarkan laporan penguji.

## Release Artifacts

| Artifact | Size | Build Status |
|---|---|---|
| app-release.apk | `[isi: ukuran build terbaru]` | `[isi]` |
| app-release.aab | `[isi: ukuran build terbaru]` | `[isi]` |

### APK Location

build/app/outputs/flutter-apk/app-release.apk

### AAB Location

build/app/outputs/bundle/release/app-release.aab

## Known Issues and Limitations

- Flutter Analyze memiliki temuan penggunaan API deprecated (18 info pada pemeriksaan Phase 4). Migrasi ditunda untuk menjaga stabilitas.
- Raster Jank masih ditemukan pada frame tertentu.
- Perbandingan memory dan startup time belum tervalidasi sepenuhnya, dan pengukuran performance dilakukan sebelum redesign antarmuka.
- Beberapa dependency belum menggunakan versi terbaru.
- Pengujian perangkat fisik Android API 36 belum dilakukan.
- Verifikasi email belum diterapkan.
- Sebagian layar masih mengakses Firestore langsung (belum dipisahkan ke lapisan ViewModel/Repository).
- Terdapat kode lama yang tidak dipakai aplikasi (`screens/quiz.dart`, `AppState`, `AppBottomNav`).
- Bukti verifikasi signature, merged manifest, dan version code build final perlu dilampirkan.

## Release Status

APK dan AAB berhasil dibangun. Functional testing dilaporkan berhasil.

Release Candidate disiapkan untuk demonstrasi dan pengumpulan proyek, dengan catatan keterbatasan dan verifikasi akhir sebagaimana tercantum dalam dokumentasi pengujian.