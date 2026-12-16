# Functional Testing — Phase 4

## 1. Tujuan

Memastikan fitur utama aplikasi IsyaratKita dapat berjalan sesuai kebutuhan fungsional setelah perbaikan kode, performance, accessibility, dan security.

## 2. Lingkungan Pengujian

- Perangkat: `[isi: tipe HP]`
- Sistem operasi: `[isi: versi Android]`
- Build mode: `[isi: debug/release]`
- Metode: Manual Black Box Testing
- Backend: Firebase Authentication dan Cloud Firestore

## 3. Hasil Pengujian

Setiap skenario mengacu pada acceptance criteria pada Dokumen Desain.

| ID | Skenario | Acceptance criteria | Hasil |
|---|---|---|---|
| US-01 | Daftar akun baru | Sandi minimal 6 karakter berisi huruf dan angka, konfirmasi harus sama, email kembar ditolak | `[isi]` |
| US-02 | Login dan logout | Data benar masuk ke Beranda, data salah menampilkan pesan | `[isi]` |
| US-02a | Login tanpa internet | Muncul pesan tidak ada koneksi, bukan pesan kata sandi salah | `[isi]` |
| US-03 | Lupa kata sandi | Email valid menerima tautan reset bila terdaftar | `[isi]` |
| US-04 | Ubah nama | Nama 1 sampai 100 karakter tersimpan dan tampil | `[isi]` |
| US-05 | Membuka modul dan materi | Hanya modul terbit yang tampil, berurutan, berisi materi | `[isi]` |
| US-05a | Progres belajar | Jumlah modul tidak menghitung modul draft | `[isi]` |
| US-06 | Mengerjakan kuis | Jawaban wajib dipilih, nilai 0 sampai 100 tersimpan | `[isi]` |
| US-06a | Kuis saat offline | Hasil tampil sekitar 3 detik dengan pesan koneksi, nilai tersimpan saat online | Lulus |
| US-07 | Kamus | Huruf dan kata dapat dicari | `[isi]` |
| US-07a | Kamus dan modul offline | Isi yang pernah dimuat tetap tampil saat mode pesawat | Lulus |
| US-07b | Modul belum pernah dibuka saat offline | Muncul pesan materi atau soal belum tersedia | Lulus |
| US-08 | Admin kelola modul | Tambah, ubah, hapus, publikasi berhasil, user biasa ditolak | `[isi]` |
| US-09 | Admin kelola asset kamus | Gambar maksimal 300 KB tersimpan dan tampil di kamus | `[isi]` |

Selain pengujian manual, validasi pendaftaran dan penanganan timeout kuis juga diuji secara otomatis.

## 4. Known Limitations

- Hasil skenario negatif dan edge case belum dirinci dalam dokumentasi ini.
- Pengujian offline tidak disertai tangkapan layar.
- Pengujian perangkat fisik terbatas pada perangkat yang tercantum pada bagian Lingkungan Pengujian.

## 5. Kesimpulan

Functional testing dilakukan sebagai tahap pengujian terakhir setelah perbaikan, penambahan fitur, dan redesign antarmuka.

Seluruh skenario yang dijalankan dilaporkan berhasil. Aplikasi dapat digunakan untuk mendemonstrasikan alur utama pembelajaran sesuai cakupan fitur yang tersedia.