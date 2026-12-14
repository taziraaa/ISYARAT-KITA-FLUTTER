# Phase 4 — panduan verifikasi Windows
Status: perubahan sumber dibuat, seluruh pengujian baru masih PENDING. Jangan mengganti bukti lama dengan klaim baru tanpa hasil aktual.

## 1. Persiapan
Backup proyek lama, ekstrak ZIP ke folder baru. Buka terminal PowerShell di root. ZIP asal tidak memiliki gradlew/gradlew.bat atau wrapper JAR. Salin ketiganya dari proyek asli yang bekerja (android/gradlew, android/gradlew.bat, android/gradle/wrapper/gradle-wrapper.jar). Jangan menimpa konfigurasi baru. Jika tidak ada, buat proyek Flutter sementara dengan SDK yang sama dan ambil wrapper dari sana; cek kompatibilitas Gradle. Pertahankan konfigurasi Firebase proyek sendiri. Jangan bagikan key.properties atau keystore.

```powershell
flutter doctor -v
flutter pub get
dart format lib/services/quiz_service.dart lib/screens/cloud_quiz.dart lib/screens/cloud_modules.dart lib/screens/login.dart lib/asset_video_player.dart test/quiz_service_test.dart integration_test
flutter analyze
flutter test --coverage
flutter devices
flutter test integration_test/navigation_test.dart -d ID_PERANGKAT
```
Bukti: P4-01-doctor-baru, P4-08-analyze-baru, P4-05-test-baru, P4-10-coverage, P4-11-integration. Coverage tersedia di coverage/lcov.info; jangan mengarang persentase. Integration test ini menguji komponen navigasi pada perangkat, bukan backend produksi. Uji login, modul, materi, kuis, penyimpanan nilai, kamus, logout secara manual dengan akun uji. Google Fonts mungkin memerlukan jaringan. Jika gagal, simpan output lengkap dan kirim untuk perbaikan.

## 2. Refactoring
Buka docs/phase4/perubahan.diff untuk bukti before/after. Screenshot pemindahan query dari cloud_quiz.dart ke quiz_service.dart (P4-07). Uji ulang kuis dan urutan soal. P4-09 lama bukan bukti kredensial yang memadai; jangan tampilkan rahasia pada screenshot.

## 3. Performance dan accessibility
Hubungkan HP, jalankan `flutter run --profile -d ID_PERANGKAT`. Buka URL DevTools yang dicetak terminal atau VS Code > Dart: Open DevTools. Performance: record saat membuka kamus, memutar video J/R, membuka modul dan kuis; ulangi 3 kali pada perangkat dan kondisi sama. Catat frame build/raster, jank, refresh rate, dan memori sebelum/sesudah pada versi lama dan baru. Screenshot P4-12-timeline dan P4-13-memory. Target: tidak ada regresi yang berarti; jangan mengklaim FPS tanpa data. Perubahan video mengurangi rebuild pada update posisi, bukan hasil profiling terukur.
Aktifkan TalkBack di Settings > Accessibility. Uji label kembali, tab, pilihan jawaban terpilih, tombol kuis nonaktif, tampil/sembunyi password, putar/jeda. Uji font 200%, kontras (4.5:1 teks normal, 3:1 teks besar), target sentuh 48dp dan overflow. Catat kegagalan, perbaiki, ulangi. Screenshot P4-14-talkback, P4-15-font, P4-16-contrast; rekaman suara/video bila perlu.

## 4. Security
Gunakan checklist SECURITY.md. Firebase Console > Firestore > Rules > Rules Playground. Gunakan UID akun uji, bukan data pribadi. Jangan ubah rules produksi sebelum backup dan uji. Bukti P4-17-rules, P4-18-user-write-denied, P4-19-user-read-allowed, P4-20-cross-user-denied, P4-21-unauth-denied, P4-22-admin-allowed. Pastikan role tidak dapat diubah user. Uji progress milik sendiri, akses progress orang lain, dan validasi skor. Jika rules gagal, ekspor rules aktual untuk revisi. Jangan screenshot token/password.

## 5. Release
Gunakan keystore lama jika aplikasi sudah pernah ditandatangani. Jika belum pernah, buat lokal dengan `keytool -genkeypair -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`. Salin android/key.properties.example menjadi android/key.properties dan isi password sendiri. Path contoh relatif ke android/app. Jangan commit file rahasia. Versi tetap 1.0.0+2; naikkan build number bila sudah pernah didistribusikan dengan angka ini.
```powershell
flutter build apk --release
flutter build appbundle --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
Verifikasi sertifikat APK menggunakan apksigner dari Android SDK build-tools: `apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-release.apk`. Verifikasi AAB dengan `jarsigner -verify build/app/outputs/bundle/release/app-release.aab`. Catat ukuran, tanggal, perangkat, versi dan hash `Get-FileHash` kedua file. Jika signature mismatch, gunakan key lama; jangan uninstall tanpa backup. Screenshot P4-23-apk, P4-24-aab, P4-25-signature, P4-26-install, P4-27-smoke. Uji login user/admin, modul, materi, kuis, progress, kamus video, logout, jaringan terputus. Isi HASIL.md dan release notes. RC1 hanya disetujui setelah semua temuan kritis ditutup.
