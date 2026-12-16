# Security Review — Phase 4

## 1. Tujuan

Melakukan pemeriksaan keamanan aplikasi IsyaratKita berdasarkan pendekatan OWASP MASVS-lite, meliputi autentikasi, otorisasi, penyimpanan, komunikasi jaringan, konfigurasi platform, dependency, dan release signing.

## 2. Firestore Security Rules

Firestore Security Rules disimpan pada file `firestore.rules` di repository dan dihubungkan melalui `firebase.json`. Aturan menerapkan pembatasan akses berdasarkan autentikasi, kepemilikan data, dan role pengguna.

- Pengguna wajib login untuk mengakses modul pembelajaran dan kamus.
- Pengguna hanya dapat membaca profil miliknya sendiri.
- Pembuatan profil dibatasi berdasarkan UID, role `user`, kesesuaian email dengan akun, dan daftar field yang diizinkan.
- Pengguna hanya dapat mengubah field `name` pada profilnya (1 sampai 100 karakter). Role tidak dapat diubah oleh pengguna.
- Data progress hanya dapat diakses pemiliknya. Field dibatasi, `lastScore` bilangan bulat 0 sampai 100, `totalQuestions` 1 sampai 100, dan `lastAttemptAt` harus waktu server.
- Pengelolaan modul, materi, soal, dan kamus dibatasi untuk admin. Field modul divalidasi dan `createdAt` tidak dapat diubah.

## 3. Authorization Testing

| ID | Skenario | Expected | Actual | Status |
|---|---|---|---|---|
| P4-35 | Akses modul tanpa login | Denied | Denied | PASS |
| P4-36b | User menghapus modul | Denied | Denied | PASS |
| P4-37 | Admin menghapus modul | Allowed | Allowed | PASS |
| P4-38 | User membaca modul | Allowed | Allowed | PASS |
| P4-38a | User membaca profil sendiri | Allowed | Allowed | PASS |
| P4-38b | User membaca profil pengguna lain | Denied | Denied | PASS |

Skenario tambahan untuk rules terbaru:

| ID | Skenario | Expected | Actual | Status |
|---|---|---|---|---|
| P5-01 | User membuat profil dengan role `admin` | Denied | `[isi]` | `[isi]` |
| P5-02 | User mengubah role profilnya sendiri | Denied | `[isi]` | `[isi]` |
| P5-03 | User mengubah nama profilnya sendiri | Allowed | `[isi]` | `[isi]` |
| P5-04 | User mengubah nama profil pengguna lain | Denied | `[isi]` | `[isi]` |
| P5-05 | User menulis modul | Denied | `[isi]` | `[isi]` |
| P5-06 | Admin menyimpan modul dengan `published`, `order`, `coverAsset` | Allowed | `[isi]` | `[isi]` |
| P5-07 | User menyimpan nilai kuis lebih dari 100 | Denied | `[isi]` | `[isi]` |
| P5-08 | User menulis dokumen kamus | Denied | `[isi]` | `[isi]` |
| P5-09 | Admin menulis dokumen kamus dengan gambar di bawah batas ukuran | Allowed | `[isi]` | `[isi]` |

Pengujian dilakukan menggunakan Firebase Rules Playground. Pengujian merupakan simulasi authorization dan tidak mengubah data Firestore.

## 4. Credential Review

Pemeriksaan terbatas terhadap source code Dart dilakukan menggunakan pencarian pola password, secret, private_key, dan BEGIN PRIVATE KEY.

Tidak ditemukan hardcoded password atau private key berdasarkan pola pencarian tersebut.

Hasil ini tidak menggantikan pemeriksaan secret secara menyeluruh.

File key.properties dan upload-keystore.jks merupakan file sensitif yang tidak boleh disertakan dalam distribusi source code publik.

## 5. Android Security Configuration

| Konfigurasi | Hasil |
|---|---|
| android:allowBackup | false |
| android:usesCleartextTraffic | false |
| android:debuggable | Tidak ditemukan pada source manifest |
| Permission INTERNET | Digunakan untuk layanan Firebase |
| Hardcoded HTTP URL | Tidak ditemukan pada folder lib |

Konfigurasi backup dan cleartext traffic telah diperiksa pada AndroidManifest.xml.

Verifikasi konfigurasi merged manifest pada APK final masih diperlukan.

## 6. Dependency Review

Pemeriksaan dilakukan menggunakan flutter pub outdated dan flutter pub get.

Hasil:

- 13 dependency dapat diperbarui dari versi yang terkunci.
- 3 dependency memiliki batasan versi terhadap versi resolvable.
- 19 package memiliki versi terbaru yang belum digunakan.
- Dependency resolution berhasil.
- Tidak muncul peringatan security advisory pada output pemeriksaan.

Upgrade dependency ditunda untuk menjaga stabilitas aplikasi menjelang release.

Tidak adanya peringatan security advisory bukan jaminan bahwa seluruh dependency bebas dari kerentanan.

## 7. MASVS-lite Checklist

| Area | Pemeriksaan | Status |
|---|---|---|
| MASVS-STORAGE | Backup protection | Configured |
| MASVS-AUTH | Firebase Authentication, reset kata sandi, aturan kata sandi | Implemented |
| MASVS-AUTH | Role-based authorization | Tested |
| MASVS-AUTH | Cross-user access protection | Tested |
| MASVS-NETWORK | Cleartext traffic protection | Configured |
| MASVS-PLATFORM | Android permission review | Reviewed |
| MASVS-CODE | Automated regression testing | 26 tests passed |
| MASVS-CODE | Dependency review | Reviewed |
| MASVS-PRIVACY | User data access restriction | Tested |
| MASVS-RESILIENCE | APK dan AAB signing | Verified pada build sebelumnya |

Checklist ini merupakan pemeriksaan terbatas yang mengacu pada kategori OWASP MASVS, bukan sertifikasi kepatuhan penuh.

## 8. Release Signing

APK dan AAB sebelumnya berhasil dibangun menggunakan release keystore dengan algoritma RSA 2048-bit.

APK berhasil diverifikasi menggunakan apksigner dengan signature scheme v2.

AAB berhasil diverifikasi menggunakan jarsigner, dengan catatan peringatan sertifikat self-signed dan perbedaan verifikasi beberapa entry antara JarFile dan JarInputStream.

Fingerprint sertifikat APK, AAB, dan keystore telah diperiksa dan sesuai.

Verifikasi ulang diperlukan setelah final release build.

## 9. Known Security Limitations

- Skor kuis yang dihitung pada sisi client masih berpotensi dimanipulasi.
- Jawaban kuis berpotensi dapat dibaca oleh client apabila disimpan dalam dokumen soal yang dapat diakses pengguna.
- Validasi field materi dan soal masih dapat diperketat.
- Verifikasi email belum diterapkan.
- Pemeriksaan hardcoded credential masih terbatas pada pola pencarian tertentu.
- Dependency belum diperbarui ke seluruh versi terbaru.
- Pengujian keamanan jaringan secara runtime belum dilakukan.
- Pengujian error handling dan autentikasi pada APK final masih perlu dilakukan.
- Belum dilakukan penetration testing secara menyeluruh.

## 10. Kesimpulan

Pemeriksaan keamanan Phase 4 menunjukkan bahwa kontrol akses Firestore pada skenario yang diuji bekerja sesuai expected result.

Konfigurasi keamanan Android telah diperiksa, dependency berhasil di-resolve, dan release signing pada build sebelumnya berhasil diverifikasi.

Risiko dan keterbatasan keamanan yang masih ditemukan telah didokumentasikan sebagai bahan pengembangan selanjutnya. Verifikasi APK final dan functional testing akan dilakukan sebelum finalisasi release.