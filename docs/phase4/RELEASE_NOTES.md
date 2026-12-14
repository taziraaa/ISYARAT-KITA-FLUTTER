# Release Notes — IsyaratKita

## Release Information

- Application: IsyaratKita
- Release: Final Phase 4 Release Candidate
- Version target: 1.0.0+3
- Target SDK: Android API 36
- Release date: 11 Desember 2026

## Improvements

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

- Automated testing: 21 tests passed pada hasil terakhir yang terverifikasi.
- Integration testing: 1 test passed pada pengujian sebelumnya.
- Code coverage baseline: 35,16%.
- Firestore authorization: 6 skenario PASS.
- Functional testing: seluruh skenario yang dijalankan dilaporkan berhasil.
- Accessibility retesting: tidak ada saran berdasarkan laporan penguji.

## Release Artifacts

| Artifact | Size | Build Status |
|---|---|---|
| app-release.apk | 64,3 MB | SUCCESS |
| app-release.aab | 66,1 MB | SUCCESS |

### APK Location

build/app/outputs/flutter-apk/app-release.apk

### AAB Location

build/app/outputs/bundle/release/app-release.aab

## Known Issues and Limitations

- Flutter Analyze masih memiliki 18 issues pada pemeriksaan terakhir.
- Raster Jank masih ditemukan pada frame tertentu.
- Perbandingan memory dan startup time belum tervalidasi sepenuhnya.
- Peningkatan performance secara keseluruhan belum dapat disimpulkan dari frame sampel.
- Beberapa dependency belum menggunakan versi terbaru.
- Fitur lupa kata sandi belum berfungsi.
- Pengujian perangkat fisik Android API 36 belum dilakukan.
- Bukti verifikasi signature, merged manifest, dan version code build final perlu dilampirkan.

## Release Status

APK dan AAB final berhasil dibangun. Functional testing dilaporkan berhasil.

Release Candidate disiapkan untuk demonstrasi dan pengumpulan Phase 4, dengan catatan keterbatasan dan verifikasi akhir sebagaimana tercantum dalam dokumentasi pengujian.