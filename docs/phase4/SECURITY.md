# Security Review (MASVS-lite) — Phase 4

## 1. Lingkungan

- Tanggal: 17 Desember 2026
- Backend: Firebase Authentication dan Cloud Firestore (project IsyaratKitaPPB)
- Metode: perbandingan rules, Firebase Rules Playground dengan akun uji user dan admin, serta pemeriksaan kode dan repository
- File bukti berada di `docs/phase4/bukti/`

## 2. Security Rules aktif

Rules aktif di Firebase Console dibandingkan dengan `firestore.rules` di repository: **identik**. Bukti: `P4-17-rules-aktif.png`.

## 3. Hasil Rules Playground

| ID | Skenario | Operasi | Expected | Actual | Status | Bukti |
|---|---|---|---|---|---|---|
| P4-21 | Baca modul tanpa login | get | Denied | Denied | PASS | `P4-21-unauth-denied.png` |
| P4-19 | User membaca modul | get | Allowed | Allowed | PASS | `P4-19-user-read-allowed.png` |
| P4-20 | User membaca profil pengguna lain | get | Denied | Denied | PASS | `P4-20-cross-user-denied.png` |
| P5-05 | User menulis modul | create | Denied | Denied | PASS | `P4-18-user-write-denied.png` |
| P5-06 | Admin menulis modul | delete (simulasi) | Allowed | Allowed | PASS | `P4-22-admin-allowed.png` |
| P5-01 | User membuat profil dengan role `admin` | create | Denied | Denied | PASS | `P5-01-buat-profil-admin-denied.png` |
| P5-02 | User mengubah role profilnya sendiri | update | Denied | Denied | PASS | `P5-02-ubah-role-denied.png` |
| P5-03 | User mengubah nama profilnya sendiri | update | Allowed | Allowed | PASS | `P5-03-ubah-nama-allowed.png` |
| P5-04 | User mengubah nama profil pengguna lain | update | Denied | Denied | PASS | `P5-04-ubah-nama-orang-denied.png` |
| P5-07 | User menyimpan nilai kuis 101 | create | Denied | Denied | tidak dapat diisolasi di Playground karena request.time; batas 0 sampai 100 dibuktikan lewat tes ProgressRepository menolak nilai di luar 0-100 dan nilai valid tersimpan di FT-U06 | `P5-07-nilai-101-denied.png` |
| P5-08 | User menulis dokumen kamus | create | Denied | Denied | PASS | `P5-08-kamus-user-denied.png` |
| P5-09 | Admin menulis dokumen kamus | create | Allowed | Allowed | PASS | `P5-09-kamus-admin-allowed.png` |

Catatan metode: P5-06 diuji dengan operasi `delete` (simulasi, tidak menghapus data) karena `create` modul mensyaratkan `createdAt == request.time`. Penyimpanan modul dengan field lengkap dibuktikan lewat functional testing AD-02 (`FT-A02-modul-publish.png`). Penyimpanan nilai kuis yang valid dibuktikan lewat US-06 (`FT-U06-kuis-hasil.png`).

## 4. Pemeriksaan kode dan konfigurasi

| Pemeriksaan | Hasil | Bukti |
|---|---|---|
| Pencarian `password`, `secret`, `apikey`, `api_key`, `token` | 39 baris di `lib`, 0 di AndroidManifest. Temuan berupa nama variabel/parameter, label UI, pemanggilan Firebase Auth, dan `apiKey` konfigurasi klien Firebase di `firebase_options.dart`. Tidak ditemukan kata sandi pengguna atau secret server yang ditulis di kode | `P4-09-kredensial-baru.png` |
| `android:allowBackup` | `false` | `P4-28-manifest.png` |
| `android:usesCleartextTraffic` | `false` | `P4-28-manifest.png` |
| File signing di Git | `key.properties` dan `*.jks` di-ignore. Satu-satunya file yang cocok dan terlacak adalah `key.properties.example` (berisi placeholder) | `P4-30-git-rahasia-bersih.png` |
| `flutter pub outdated` | Paket Firebase tertinggal satu versi minor. Versi mayor baru tersedia untuk `google_fonts`, `package_info_plus`, `flutter_lints` | `pub-outdated.txt`, `P4-29-pub-outdated.png` |

## 5. Temuan dan tindakan

| Temuan | Risiko | Tindakan | Status |
|---|---|---|---|
| `apiKey` Firebase ada di `firebase_options.dart` dan terlacak Git | Rendah. Ini pengenal klien, akses data dibatasi Auth dan Security Rules, tetapi key tanpa pembatasan dapat disalahgunakan untuk kuota | Disarankan membatasi API key di Google Cloud Console dan mempertimbangkan Firebase App Check | Dicatat |
| Nilai kuis dihitung di sisi klien | Sedang. User yang login dapat mengirim nilai 0-100 ke progresnya sendiri tanpa mengerjakan kuis. Rules hanya memvalidasi pemilik, tipe, dan rentang | Perlu penilaian di sisi server (mis. Cloud Functions) bila nilai dipakai untuk keperluan resmi | Diterima untuk RC1 |
| Dependency tidak pada versi terbaru | Rendah | Upgrade ditunda menjelang rilis, terutama versi mayor, dan dilakukan terpisah dengan pengujian ulang | Ditunda |

## 6. Keterbatasan

- Rules Playground adalah simulasi dan bukan penetration test.
- Review terbatas pada area MASVS-lite di atas (otorisasi, kredensial, konfigurasi platform, dependency, file signing).
- Verifikasi release signing dilakukan pada tahap release build (Langkah 6).