# RELEASE NOTES — ISYARAT KITA

## 1. Informasi Release

- Nama aplikasi: ISYARAT KITA
- Tim pengembang: W girls
- Versi: 1.0.0+2
- Build number: 2
- Status: Release Candidate 1 (RC1)
- Tanggal release: 11 Desember 2026
- Platform: Android
- Target SDK: API 36
- Package ID: com.isyaratkita.isyarat_kita

## 2. Fitur Utama

- Autentikasi pengguna.
- Halaman utama aplikasi.
- Modul pembelajaran bahasa isyarat.
- Materi pembelajaran.
- Kuis dan hasil evaluasi.
- Penyimpanan progress belajar menggunakan Firebase Firestore.
- Logout pengguna.

## 3. Release Artifacts

| Artifact | Ukuran build | Status |
|---|---:|---|
| app-release.apk | 64.3 MB | Signed |
| app-release.aab | 66.1 MB | Signed |

Lokasi APK:
`build/app/outputs/flutter-apk/app-release.apk`

Lokasi AAB:
`build/app/outputs/bundle/release/app-release.aab`

## 4. Signing dan Versioning

- Keystore alias: upload
- Certificate owner: W girls
- Key algorithm: RSA 2048-bit
- Masa berlaku sertifikat: 28 April 2054
- Verifikasi signature APK: berhasil.
- Verifikasi signature AAB: berhasil dengan peringatan.
- Fingerprint SHA-256 APK, AAB, dan keystore: cocok.

Peringatan AAB mencakup sertifikat self-signed dan perbedaan verifikasi beberapa entri antara JarFile dan JarInputStream. Peringatan tersebut dicatat sebagai bagian dari evaluasi release.

## 5. Hasil Automated Testing

| Pengujian | Hasil |
|---|---|
| Unit dan widget testing | 21 pengujian berhasil |
| Integration testing | 1 pengujian berhasil |
| Line coverage terukur | 35.16% (224/637) |
| Flutter analyze | 0 error, 0 warning, 18 info |

Temuan analyzer berupa penggunaan API deprecated. Migrasi API ditunda untuk menjaga stabilitas release candidate.

## 6. Pengujian Perangkat Fisik

- Perangkat: Samsung Galaxy A52 (SM-A525F)
- Sistem operasi: Android 14
- API Level: 34
- Arsitektur: ARM64
- Instalasi signed APK: berhasil.
- Pembukaan aplikasi: berhasil.

### Hasil Smoke Testing

| ID | Skenario | Status |
|---|---|---|
| P4-48a | Login | PASS |
| P4-48b | Halaman utama | PASS |
| P4-48c | Daftar modul | PASS |
| P4-48d | Materi pembelajaran | PASS |
| P4-48e | Pemutaran video | N/A |
| P4-48f | Pengerjaan kuis | PASS |
| P4-48g | Hasil kuis | PASS |
| P4-48h | Penyimpanan progress | PASS |
| P4-48i | Logout | PASS |

Ringkasan: 8 PASS, 0 FAIL, dan 1 N/A.

Pass rate smoke testing: 100% dari skenario yang berlaku.

Verifikasi Firestore menunjukkan skor kuis sebesar 71 dengan total 7 soal. Skor yang tersimpan sesuai dengan skor pada aplikasi.

## 7. Kendala Deployment dan Penyelesaian

| Kendala | Penyelesaian |
|---|---|
| INSTALL_FAILED_VERIFICATION_FAILURE | Pemeriksaan pengaturan keamanan perangkat dan percobaan instalasi ulang. |
| INSTALL_FAILED_UPDATE_INCOMPATIBLE | Identifikasi konflik signature dengan aplikasi lama. |
| DELETE_FAILED_INTERNAL_ERROR | Penghapusan aplikasi lama secara manual melalui perangkat. |

Setelah aplikasi lama dihapus, signed APK berhasil diinstal dan dijalankan pada perangkat fisik.

## 8. Known Limitations

- Fitur pemutaran video belum tersedia pada APK RC1.
- Masih terdapat 18 informasi deprecated API pada Flutter analyzer.
- Line coverage terukur masih 35.16%.
- Pengujian performance dan accessibility belum selesai.
- Pemeriksaan keamanan lanjutan masih diperlukan.
- Pengujian perangkat fisik pada Android API 36 belum dilakukan.

## 9. Security Notes

- APK dan AAB menggunakan release signing.
- Keystore dan key.properties tidak boleh didistribusikan bersama source code.
- Pemeriksaan Firebase Security Rules telah dilakukan sebagian.
- Detail evaluasi keamanan tersedia pada SECURITY.md.

## 10. Kesimpulan

ISYARAT KITA versi 1.0.0+2 berhasil dibangun sebagai Release Candidate 1 dalam format signed APK dan AAB.

Signed APK berhasil diinstal dan dijalankan pada perangkat Android fisik. Seluruh skenario smoke testing yang berlaku berhasil berdasarkan hasil pengujian.

RC1 dapat digunakan untuk demonstrasi dan pengujian lanjutan. Penyelesaian evaluasi performance, accessibility, functional testing, dan security review tetap diperlukan sebelum menyatakan seluruh Phase 4 selesai.