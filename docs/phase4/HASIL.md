# Hasil Phase 4 — IsyaratKita

## 1. Automated Testing and Defect Resolution

Diukur pasca-refactor MVVM, 17 Desember 2026.

| Pengujian | Hasil | Bukti |
|---|---|---|
| Unit dan widget test (`flutter test --coverage`) | 75 tes, semua lulus | `bukti/test.txt`, `bukti/P4-05-test-baru-A.png`, `bukti/P4-05-test-baru-B.png` |
| Code coverage (baris, dari `coverage/lcov.info`) | 30,86% (1493/4838 baris) | `bukti/P4-10-coverage.png` |
| Integration test di Samsung SM A525F, Android 14 (API 34) | 5 skenario lulus: login, empat tab, alur inti (materi, kuis, simpan nilai), edit nama, logout | `bukti/integration.txt`, `bukti/P4-11-integration.png` |

### Defect resolution

| ID | Temuan | Penyebab | Perbaikan | Tes yang menjaga |
|---|---|---|---|---|
| D-01 | Email admin kosong di Akun | Email dibaca dari dokumen Firestore, bukan Auth | Email Auth jadi cadangan di `AuthViewModel` | `AuthViewModel.email (D-01) memakai email Auth bila profil tidak punya email` (`admin_view_model_test.dart`) |
| D-02 | Integration test `Empat tab` dan `Alur inti` gagal pada run pertama | `find.byIcon` juga cocok dengan ikon kartu modul di Beranda, sehingga yang diketuk kartu, bukan tab | Ikon dicari hanya di dalam `UserBottomNav` | `integration_test/app_flow_test.dart` |
| D-03 | Sisi admin tidak punya tes otomatis (ditemukan saat cek risiko) | Tes awal hanya mencakup sisi user | Tes ditambah untuk `AdminModulViewModel` (tambah, ubah, terbitkan, hapus, error dan retry) dan `validasiSoal` | `admin_view_model_test.dart` |

### Batasan pengujian

- Integration test memakai Firestore palsu dan auth palsu, sehingga yang diuji adalah alur aplikasi dan integrasi ViewModel-Repository, bukan backend produksi. Backend produksi diuji lewat functional testing manual dan Rules Playground.
- Layar admin (`lib/admin/screens`, `lib/admin/sheets`) tidak memiliki tes otomatis dan diuji secara manual pada functional testing (AD-01 sampai AD-06).

## 2. Code Quality and Refactoring

Kode direfactor ke arsitektur View, ViewModel, Repository (Provider), termasuk migrasi ke `material_ui`. Diukur 17 Desember 2026.

| Pemeriksaan | Hasil | Bukti |
|---|---|---|
| `flutter analyze` | No issues found | `bukti/analyze.txt`, `bukti/P4-08-analyze-baru.png` |
| Import `cloud_firestore`/`firebase_auth` di UI, ViewModel, dan model | 0 pelanggaran | `bukti/P4-07-layer-bersih.png` |
| `FirebaseFirestore.instance`/`FirebaseAuth.instance` di luar `lib/repositories`, `lib/main.dart`, dan `lib/services/migrasi_modul_service.dart` | 0 | `bukti/P4-07-layer-bersih.png` |
| Kode lama yang tidak terpakai (`data.dart`, `screens/quiz.dart`, `AppState`) | Sudah dihapus, 0 referensi tersisa | `bukti/P4-31-kode-mati.png` |

### Ringkasan refactor

Dibandingkan dengan commit `33e586b` (sebelum refactor), folder `lib` dan `test`, diukur sebelum penambahan `admin_view_model_test.dart`: 125 file berubah, 4193 baris ditambah, 3127 baris dihapus (`bukti/P4-33-ringkasan-refactor.png`).

- Struktur hasil: 11 file di `lib/models`, 9 file di `lib/repositories`, 13 file di `lib/viewmodels`.
- Service lama digantikan lapisan repository: `kamus_service`, `modul_detail_service`, `modul_service`, `progress_service`, `quiz_service`.
- File kode lama yang dihapus: `lib/data.dart`, `lib/screens/quiz.dart`, `lib/admin/admin_data.dart`, `lib/admin/models/modul_row.dart`.
- Tes lama untuk service dan state yang sudah tidak ada ikut dihapus. `test/cloud_quiz_timeout_test.dart` tidak hilang, melainkan berada di `test/screens/`.

## 3. Performance and Accessibility

Diukur 17 Desember 2026 pada Samsung SM A525F (Android 14). Rincian ada di `PERFORMANCE_ACCESSIBILITY.md`.

- Tiga rekaman DevTools (build profile) pada alur Kamus, modul, kuis: 60, 59, dan 60 FPS rata-rata. Frame jank masih muncul sesekali, dengan waktu raster 17,5 sampai 22,7 ms pada frame yang diperiksa.
- Dart Heap 12,2 MB di awal dan 15,8 MB setelah rekaman pertama.
- TalkBack: ikon lihat kata sandi dan status terpilih pada jawaban kuis terbaca.
- Font maksimum: tidak ada overflow, tetapi ada teks terpotong di Beranda dan header kuis (belum diperbaiki).
- Accessibility Scanner: 29 saran sebelum perbaikan, 13 sesudah (perbaikan kontras placeholder, navigasi bawah, dan tombol kembali). Sisa saran adalah target sentuh di Kamus.

## 4. Security Review

Diperiksa 17 Desember 2026. Rincian ada di `SECURITY.md`.

- Rules aktif di Firebase Console identik dengan `firestore.rules` di repository.
- 12 skenario otorisasi di Rules Playground: 11 sesuai expected result dan PASS. Skenario P5-07 (nilai 101) hasilnya Denied, tetapi penyebabnya tidak dapat diisolasi di Playground karena `request.time`, sehingga batas 0 sampai 100 dibuktikan lewat tes `ProgressRepository`.
- Tidak ditemukan kata sandi pengguna atau secret server yang ditulis di kode. `apiKey` konfigurasi klien Firebase dicatat sebagai temuan risiko rendah.
- `allowBackup` dan `usesCleartextTraffic` bernilai `false`.
- `key.properties` dan keystore tidak terlacak Git.
- Risiko yang diterima untuk RC1: nilai kuis dihitung di sisi klien.

## 5. Release Build

Build 17 Desember 2026, versi 1.0.0+3, target SDK 36.

| Berkas | Ukuran | SHA-256 |
|---|---:|---|
| `app-release.apk` | 65,3 MB | `5B08F80B...24359BBA` |
| `app-release.aab` | 67,0 MB | `65010E6D...F6ADB` |

- Hash lengkap ada di `../../RELEASE_NOTES.md` dan `bukti/hash-sha256.txt`.
- Tanda tangan: RSA 2048-bit. APK terverifikasi skema v2 (`apksigner verify`), AAB `jar verified`. Bukti `bukti/P4-25-signature.png`.
- APK terpasang di perangkat Android (`bukti/P4-26-install.jpeg`) dan lolos smoke test: beranda, kuis, kamus dengan video, mode offline, dan admin (`bukti/P4-27-smoke-*.jpeg`).
- Keystore dan `key.properties` tidak terlacak Git.

## 6. Supporting Documentation

- `FUNCTIONAL_TESTING.md`
- `PERFORMANCE_ACCESSIBILITY.md`
- `SECURITY.md`
- `../../RELEASE_NOTES.md`

## 7. Kesimpulan

Phase 4 mencakup refactor ke arsitektur View-ViewModel-Repository, automated testing (75 tes unit dan widget serta 5 skenario integration test), functional testing manual (19 dari 19 lulus), pengukuran performance dan accessibility dengan perbaikan nyata pada kontras dan target sentuh, security review MASVS-lite, serta release build bertanda tangan (APK dan AAB, versi 1.0.0+3).

Keterbatasan yang tercatat: coverage 30,86% dan layar admin tanpa tes otomatis, penilaian kuis di sisi klien, teks terpotong pada font maksimum, 13 saran target sentuh di Kamus, serta pengujian pada perangkat terbatas. Hal-hal tersebut menjadi bahan pengembangan berikutnya.