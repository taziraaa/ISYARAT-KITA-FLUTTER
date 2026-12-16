# Performance & Accessibility Report — Phase 4

## 1. Lingkungan Pengujian

- Aplikasi: IsyaratKita
- Perangkat: Samsung Galaxy A52 (SM-A525F)
- Sistem operasi: Android 14 (API 34)
- Arsitektur: ARM64
- Build mode: Profile
- Tools: Flutter DevTools, ADB, Accessibility Scanner
- Catatan: pengukuran pada dokumen ini dilakukan sebelum redesign antarmuka.

## 2. Perbaikan Kode (P4-32)

### Accessibility

- Meningkatkan kontras hint pada kolom email dan kata sandi dengan mengganti AppColors.muted menjadi AppColors.body.
- Mengganti GestureDetector menjadi TextButton pada tombol lupa kata sandi dengan target sentuh minimal 48 dp.
- Menggunakan IconButton pada avatar profil dengan target sentuh minimal 48 dp dan tooltip.
- Menggunakan TextButton pada tombol Lihat semua dengan target sentuh minimal 48 dp.
- Mengevaluasi ukuran kartu modul dan melakukan pemindaian ulang ketika kartu terlihat sepenuhnya.

### Performance

- Menggunakan kembali instance stream Firestore pada HomeScreen.
- Menggunakan kembali instance stream Firestore pada FirebaseProgressCard.
- Menggunakan satu instance RegExp untuk proses sorting modul.
- Mengurangi potensi pembuatan ulang stream dan objek yang tidak diperlukan.

### File yang Diubah

- lib/screens/login.dart
- lib/widgets.dart
- lib/screens/home.dart
- lib/components/firebase_progress_card.dart

## 3. Performance Retesting (P4-33)

| Parameter | Before | After | Perubahan |
|---|---:|---:|---:|
| Average FPS | 60 FPS | 60 FPS | Stabil |
| Build Time | 0,5 ms | 0,2 ms | -60% |
| Paint Time | 1,0 ms | 0,3 ms | -70% |
| Raster Time | 21,8 ms | 19,0 ms | -12,84% |

Waktu rendering pada frame sampel mengalami penurunan. Namun, Raster Jank masih ditemukan karena raster time melebihi frame budget 16,67 ms pada 60 Hz.

Perbandingan frame sampel belum membuktikan peningkatan performance secara keseluruhan maupun hubungan sebab-akibat langsung dengan optimasi kode.

## 4. Memory Profiling

| Kondisi | Before | After |
|---|---:|---:|
| Dart Heap awal | 16,6 MB | 16,8 MB |
| Setelah navigasi | 17,1 MB | 16,8 MB |
| Setelah Garbage Collection | 15,1 MB | 16,8 MB |

Pengukuran setelah perbaikan menunjukkan nilai yang sama pada ketiga kondisi. Terdapat kemungkinan tabel Profile Memory belum diperbarui.

Hasil belum cukup untuk menyimpulkan peningkatan efisiensi memori atau memastikan tidak adanya memory leak.

## 5. CPU Profiling

| Method (Self Time) | Before | After |
|---|---:|---:|
| _reportTaskEvent | 19,76% | 20,10% |
| _scheduleFrame | 6,71% | 6,29% |
| FlutterView._render | 6,71% | 6,86% |
| _pushOffset | 3,16% | 3,74% |
| _NativeEngineLayer._dispose | 1,54% | 1,99% |

CPU Bottom Up dan Flame Chart berhasil direkam. Aktivitas rendering dan gesture masih terlihat dominan.

Durasi sampling berbeda, yaitu 2,7 detik sebelum perbaikan dan 2,0 detik setelah perbaikan. Oleh karena itu, penurunan penggunaan CPU secara keseluruhan belum dapat disimpulkan.

## 6. Startup Time

### Before

- Percobaan 1: 1472 ms
- Percobaan 2: 1398 ms
- Percobaan 3: 1370 ms
- Rata-rata TotalTime: 1413,33 ms
- LaunchState: COLD

### After

- Percobaan 1: 3022 ms
- Percobaan 2: 3025 ms
- Percobaan 3: 3023 ms
- Rata-rata WaitTime: 3023,33 ms
- LaunchState: UNKNOWN

Hasil pengukuran setelah perbaikan tidak menampilkan TotalTime dan menggunakan LaunchState UNKNOWN. Oleh karena itu, hasil belum dapat dibandingkan secara langsung dengan baseline cold startup.

## 7. Accessibility Retesting

| Temuan | Before | After |
|---|---|---|
| Kontras email | 3,52:1 | Tidak ada saran |
| Kontras kata sandi | 3,52:1 | Tidak ada saran |
| Target sentuh lupa kata sandi | 20 dp | Tidak ada saran |
| Target sentuh avatar profil | 44 dp | Tidak ada saran |
| Target sentuh Lihat semua | 26 dp | Tidak ada saran |
| Target sentuh kartu modul kiri | 14 dp | Tidak ada saran |
| Target sentuh kartu modul kanan | 14 dp | Tidak ada saran |

Berdasarkan hasil pemindaian ulang yang dilaporkan penguji, jumlah temuan Accessibility Scanner berkurang dari 7 menjadi 0 pada halaman yang diuji.

Temuan kartu modul sebelumnya diduga disebabkan oleh posisi kartu yang terpotong pada batas layar.

Hasil ini menunjukkan perbaikan aksesibilitas pada skenario yang diuji, tetapi tidak menjamin kepatuhan terhadap seluruh standar WCAG.

## 8. Regression Testing

| Pengujian | Before | After |
|---|---|---|
| Flutter Analyze | 18 issues | 18 issues |
| Automated Test Passed | 21 | 21 |
| Automated Test Failed | 0 | 0 |

Seluruh automated test tetap lulus setelah perubahan kode. Jumlah temuan analyzer tidak bertambah, tetapi rincian temuan setelah perubahan belum diverifikasi ulang.

## 9. Known Limitations

- Raster Jank masih ditemukan pada beberapa frame.
- Pengukuran memory setelah perbaikan memerlukan validasi tambahan.
- Startup time setelah perbaikan belum dapat dibandingkan dengan baseline.
- Pengukuran CPU menggunakan durasi sampling yang berbeda.
- Accessibility Scanner tidak mencakup seluruh aspek aksesibilitas.
- Duplikasi listener Firestore belum dihilangkan karena terdapat perbedaan cakupan data modul.
- Lifecycle stream perlu diverifikasi melalui pengujian logout dan pergantian akun.
- Pengukuran performance dan accessibility dilakukan pada antarmuka sebelum redesign, sehingga hasilnya belum mewakili tampilan terbaru.

## 10. Kesimpulan

Perbaikan Phase 4 difokuskan pada peningkatan aksesibilitas dan efisiensi penggunaan komponen aplikasi tanpa menambahkan fitur baru.

Pemindaian ulang aksesibilitas dilaporkan tidak menghasilkan saran tambahan. Waktu rendering pada frame sampel menurun sebesar 12,84% dengan rata-rata FPS tetap stabil pada 60 FPS.

Seluruh 21 automated test berhasil dijalankan setelah perubahan kode. Keterbatasan pengukuran performance dicatat sebagai bahan evaluasi dan pengembangan selanjutnya.