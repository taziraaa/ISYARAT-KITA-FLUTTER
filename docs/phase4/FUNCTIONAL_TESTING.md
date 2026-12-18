# Functional Testing — Phase 4

## 1. Tujuan

Memastikan fitur utama aplikasi IsyaratKita berjalan sesuai kebutuhan fungsional setelah refactor ke arsitektur View-ViewModel-Repository.

## 2. Lingkungan Pengujian

- Perangkat: Samsung SM A525F
- Sistem operasi: Android 14 (API 34)
- Build mode: debug (`flutter run`)
- Tanggal: 17 Desember 2026
- Metode: Manual Black Box Testing, dengan akun uji user dan admin
- Backend: Firebase Authentication dan Cloud Firestore

## 3. Hasil Pengujian

File bukti berada di `docs/phase4/bukti/`.

### 3.1 Skenario user

| ID | Skenario | Hasil yang diharapkan | Hasil | Bukti |
|---|---|---|---|---|
| US-01 | Daftar akun baru | Sandi lemah ditolak, email kembar ditolak | LULUS | `FT-U01-register-validasi.jpeg` |
| US-02 | Login lalu logout | Masuk ke Beranda, logout kembali ke layar login | LULUS | `FT-U02-login-beranda.jpeg` |
| US-02a | Login saat mode pesawat | Muncul pesan koneksi, bukan "sandi salah" | LULUS | `FT-U03-login-offline.jpeg` |
| US-03 | Lupa kata sandi | Muncul konfirmasi pengiriman tautan | LULUS | `FT-U04-lupa-sandi.jpeg` |
| US-04 | Ubah nama di Profil | Nama baru tersimpan dan tampil | LULUS | `FT-U08-profil-nama.jpeg` |
| US-05 | Daftar modul dan materi | Hanya modul terbit yang tampil, materi dapat dibuka | LULUS | `FT-U05-modul-list.jpeg` |
| US-06 | Mengerjakan kuis | Hasil tampil dan nilai tersimpan | LULUS | `FT-U06-kuis-hasil.jpeg` |
| US-06a | Kuis saat offline | Hasil tampil sekitar 3 detik dengan pesan koneksi, nilai tersimpan saat online kembali | LULUS | `FT-U07-kuis-offline.jpeg` |
| US-07 | Kamus | Kata dapat dicari, detail huruf J/R/Y menampilkan video | LULUS | `FT-U09-kamus-detail.jpeg` |
| US-07a | Kamus dan modul saat mode pesawat | Isi yang pernah dimuat tetap tampil | LULUS | `FT-U10-kamus-offline.jpeg` |

### 3.2 Skenario admin

| ID | Skenario | Hasil yang diharapkan | Hasil | Bukti |
|---|---|---|---|---|
| AD-01 | Dashboard | Jumlah modul, materi, dan soal tampil | LULUS | `FT-A01-dashboard.jpeg` |
| AD-02 | Kelola modul | Tambah, ubah, publish/unpublish, dan hapus berhasil | LULUS | `FT-A02-modul-publish.jpeg` |
| AD-03 | Edit materi dan soal | Soal yang belum lengkap ditolak, yang lengkap tersimpan | LULUS | `FT-A03-soal-validasi.jpeg` |
| AD-04 | Aset kamus | Aset dapat ditambah dan dihapus | LULUS | `FT-A04-aset-kamus.jpeg` |
| AD-05 | Halaman Akun | Nama dan email admin tampil (termasuk verifikasi D-01) | LULUS | `FT-A05-akun.jpeg` |
| AD-06 | Logout | Kembali ke layar login | LULUS | `FT-A06-logout.jpeg` |

### 3.3 Skenario negatif

| ID | Skenario | Hasil yang diharapkan | Hasil | Bukti |
|---|---|---|---|---|
| NG-01 | Input kosong | Muncul pesan validasi | LULUS | `FT-N01-input-kosong.jpeg` |
| NG-02 | Sandi salah | Muncul pesan sandi salah | LULUS | `FT-N02-sandi-salah.jpeg` |
| NG-03 | Koneksi diputus sebelum nilai kuis disimpan | Muncul pesan koneksi, aplikasi tidak crash atau loading terus | LULUS | `FT-N03-koneksi-putus.jpeg` |

## 4. Known Limitations

- Pengujian dilakukan pada satu perangkat fisik dengan build debug.
- Gambar dari galeri otomatis dikecilkan (maksimal 1000x1000 px, kualitas 75%) dan ditolak bila hasilnya masih di atas 300 KB. Jalur penolakan gambar di atas 300 KB tidak diuji secara manual.
- Penolakan akses admin untuk akun user biasa diuji terpisah pada security review (Phase 4 Langkah 5).

## 5. Kesimpulan

Seluruh 19 skenario (10 user, 6 admin, 3 negatif) lulus pada perangkat uji. Tidak ditemukan defect baru selama functional testing.