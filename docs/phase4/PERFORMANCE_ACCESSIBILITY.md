# Performance dan Accessibility — Phase 4

## 1. Lingkungan Pengujian

- Perangkat: Samsung SM A525F, Android 14 (API 34)
- Tanggal: 17 Desember 2026
- Flutter 3.47.5 (stable), Dart 3.13.4, renderer Impeller
- Alat: Flutter DevTools (build profile), TalkBack, Accessibility Scanner (Google)
- File bukti berada di `docs/phase4/bukti/`

## 2. Performance

### 2.1 Frame rendering

Alur yang sama direkam tiga kali: Kamus (huruf A, B, D, Q, J, R, Y), membuka satu modul, lalu mengerjakan kuis sampai nilai tampil.

| Rekaman | FPS rata-rata | UI pada frame jank yang diperiksa | Raster pada frame jank yang diperiksa |
|---|---:|---:|---:|
| 1 | 60 | 2,7 ms | 17,5 ms |
| 2 | 59 | 2,0 ms | 18,1 ms |
| 3 | 60 | 8,3 ms | 22,7 ms |

Bukti: `P4-12-timeline.png` (rekaman 1).

FPS rata-rata stabil di 59-60. Frame jank masih muncul sesekali. Pada ketiga frame yang diperiksa, waktu raster melewati batas 16,7 ms (60 FPS) sementara waktu UI berada di bawahnya, sehingga bebannya ada di sisi raster. Dugaan penyebab adalah gambar isyarat berukuran besar (PNG hingga sekitar 560 KB); dugaan ini belum diverifikasi dan tidak ada optimasi performa yang dilakukan pada tahap ini.

### 2.2 Memori

| Metrik | Awal (Beranda) | Akhir (setelah rekaman 1) |
|---|---:|---:|
| Dart Heap | 12,2 MB | 15,8 MB |
| Garis oranye pada grafik DevTools (perkiraan visual) | sekitar 225 MB | sekitar 410 MB |

Bukti: `P4-13-memory-awal.png`, `P4-13-memory-akhir.png`. Pengukuran ini hanya dua titik dalam satu sesi, sehingga tidak dapat dipakai untuk menyimpulkan ada atau tidaknya memory leak.

## 3. Accessibility

### 3.1 TalkBack

| Elemen | Yang diucapkan | Hasil | Bukti |
|---|---|---|---|
| Ikon mata di kolom kata sandi (Login) | "tampilkan" | LULUS | `P4-14-talkback-login.png` |
| Pilihan jawaban kuis yang dipilih | "komunitas tuli, selected" | LULUS | `P4-14-talkback-kuis.png` |

### 3.2 Ukuran font besar

Pada ukuran font maksimum, tidak ada overflow (tanpa garis kuning-hitam). Ditemukan teks terpotong di Beranda (judul kartu modul terpecah di tengah kata, deskripsi terpotong) dan label "Kuis BISINDO" di header kuis terpotong. Pemeriksaan hanya mencakup tampilan awal tiap layar. Bukti: `P4-15-font-login*.png`, `P4-15-font-beranda*.png`, `P4-15-font-kamus*.png`, `P4-15-font-kuis*.png`

### 3.3 Accessibility Scanner: sebelum dan sesudah perbaikan

Perbaikan yang dilakukan (commit `0efcf47`):

1. Warna placeholder `#74868A` menjadi `#65777B` (kontras di atas putih 3,80 menjadi 4,69).
2. Tinggi dan lebar minimum tombol navigasi bawah 46dp menjadi 48dp.
3. Tombol kembali 44dp menjadi 48dp.

| Layar | Saran sebelum | Saran sesudah | Bukti |
|---|---:|---:|---|
| Login | 2 | 0 | `P4-16-contrast-login.png`, `P4-16-contrast-login-sesudah.png` |
| Beranda | 4 | 0 | `P4-16-contrast-beranda.png`, `P4-16-contrast-beranda-sesudah.png` |
| Kamus | 18 | 13 | `P4-16-contrast-kamus.png`, `P4-16-contrast-kamus-sesudah.png` |
| Kuis | 1 | 0 | `P4-16-contrast-kuis.png`, `P4-16-contrast-kuis-sesudah.png` |
| Profil | 4 | 0 | `P4-16-contrast-profil.png`, `P4-16-contrast-profil-sesudah.png` |
| **Total** | **29** | **13** | |

## 4. Keterbatasan

- 13 saran target sentuh di Kamus belum diperbaiki: area input kolom cari (21dp) dan tombol huruf (47dp; baris yang terpotong oleh navigasi bawah terbaca 29dp).
- Pengujian dilakukan pada satu perangkat.
- Nilai frame diambil dari satu frame jank yang diperiksa per rekaman, bukan statistik seluruh frame.