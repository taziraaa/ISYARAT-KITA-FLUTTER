# Panduan uji setelah revisi

## Sebelum menjalankan

1. Buat salinan/branch Git baru untuk revisi ini. Jangan langsung menimpa branch `phase-4-quality-release`.
2. Periksa `android/local.properties` agar path Flutter SDK dan Android SDK sesuai laptop. File tersebut bersifat lokal dan jangan di-commit.
3. Jalankan:

```bash
flutter pub get
flutter doctor -v
flutter analyze
flutter test
```

## Migrasi isi modul

1. Jalankan aplikasi dan login menggunakan akun admin.
2. Buka tab **Modul**.
3. Tekan **Siapkan 5 Modul Bawaan** dan konfirmasi.
4. Periksa notifikasi jumlah modul, materi, dan soal yang ditambahkan.
5. Periksa dokumen `modul-01` hingga `modul-05` di Firestore. Setiap modul yang sebelumnya kosong seharusnya memiliki 3 dokumen di subkoleksi `materi` dan 5 dokumen di `soal`.
6. Jangan jalankan migrasi saat sedang ada proses admin lain yang mengedit modul.

## Uji sebagai user

- Tab Modul menampilkan daftar Firestore tanpa tombol "Lihat Modul Online".
- Modul berstatus draft tidak tampak di beranda maupun tab Modul; modul lama tanpa field publikasi tetap terlihat.
- Ketuk setiap kartu modul; judul, deskripsi, sampul, dan tiga materi tampil.
- Ilustrasi pada kartu/materi tampil dan tidak ada broken asset.
- Video materi yang dipilih admin (J, R, atau Y) dapat diputar.
- Tombol Kuis membuka lima soal untuk modul yang baru disiapkan.
- Setelah kuis selesai, skor tersimpan pada `users/{uid}/progress/{moduleId}`.
- Progres di tab Modul bertambah berdasarkan dokumen hasil kuis.
- Kamus menampilkan banner A–Z, 26 pilihan huruf, dan kosakata/aset yang sudah tersedia.

## Uji sebagai admin

- Dashboard hanya menyediakan Kelola Asset dan Kelola Modul.
- Bottom navigation hanya Dashboard, Asset, dan Modul.
- Tidak ada tab/halaman/statistik Donasi.
- Tab Modul tetap bisa menambah, mengedit judul/deskripsi, mengelola materi/kuis, dan menghapus modul.
- Editor dapat memilih ilustrasi sampul dan ilustrasi materi dari daftar aset lokal.
- Modul baru berstatus draft; pilih **Publikasikan** dan pastikan modul muncul pada akun user.
- Ubah modul publik menjadi draft dan pastikan modul menghilang dari beranda, daftar, serta halaman baca user.
- Simpan satu perubahan percobaan lalu pastikan dokumen dan subkoleksi Firestore berubah setelah aplikasi dibuka kembali.
- Hapus modul percobaan dan pastikan dokumen modul, materi, serta kuisnya sudah terhapus.

## Uji perangkat & build

```bash
flutter run -d <ID_PERANGKAT>
flutter build apk --debug
flutter build apk --release
flutter build appbundle --release
```

Tes debug dan release di HP fisik. Pastikan login user/admin, materi, kuis, video Kamus, dan penyimpanan progres berjalan. Catat error yang muncul; jangan menganggap lulus sebelum pengujian benar-benar dijalankan.
