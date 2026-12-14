# Catatan revisi IsyaratKita

## Perubahan yang diterapkan

1. **Jalur modul user disatukan.** Tab Modul sekarang membaca koleksi Firestore `moduls` langsung. Tombol "Lihat Modul Online" dan halaman modul online terpisah tidak lagi ditampilkan untuk user. User membuka materi dari kartu modul biasa.
2. **Navigasi admin diringkas.** Dashboard dan bottom navigation admin hanya menampilkan Dashboard, Asset, dan Modul. Tombol dashboard "Kelola Modul Online" yang menuju halaman sama dihapus; pengelolaan tetap tersedia dari menu/tab Kelola Modul.
3. **Fitur donasi dihapus dari antarmuka admin.** Tab Donasi, menu laporan donasi, statistik donasi, dan data contoh donasi dihapus.
4. **Konten awal tersedia.** Migrasi admin menyiapkan lima modul, masing-masing tiga materi dan lima soal pilihan ganda, hanya saat subkoleksi masing-masing kosong. Data yang sudah ada tidak ditimpa.
5. **Aset materi tersedia.** Model dan layanan detail modul dapat membaca/menyimpan `coverAsset` dan `assetPath` sebagai path aset lokal. Editor admin menyediakan pilihan ilustrasi bawaan untuk sampul dan materi.
6. **UI diperbarui.** Palet warna diperbarui ke teal/biru/coral; daftar modul memiliki kartu ilustrasi, ringkasan progres Firestore, status selesai, dan animasi masuk. Indeks alfabet Kamus mendapat banner visual dan transisi pilihan huruf.
7. **Logo diperbarui.** Logo di aplikasi dan ikon launcher Android menggunakan mark baru.
8. **Toolchain Android diselaraskan.** AGP 9.3.1, Gradle 9.5.0, KGP 2.4.20, compileSdk 36, dan targetSdk 36.
9. **Siklus publikasi modul dilengkapi.** Modul baru menjadi draft sampai admin mempublikasikannya; daftar, beranda, dan halaman materi user menyembunyikan draft. Dokumen lama tanpa status tetap dianggap publik.
10. **Penghapusan modul dibersihkan.** Menghapus modul juga menghapus subdokumen materi dan kuis agar tidak meninggalkan data yatim.
11. **Materi video lokal didukung.** Editor dan halaman baca dapat menampilkan video alfabet J, R, dan Y yang sudah dibundel bersama ilustrasi yang tersedia.

## Hal yang sengaja tidak dilakukan

- Gambar/video yang dipilih dari galeri di editor modul belum diunggah ke Firebase Storage. Editor modul sekarang menggunakan aset lokal yang sudah disertakan agar penyimpanan Firestore tidak menjanjikan upload media yang belum tersedia.
- Aset yang ditambahkan melalui tab Kelola Asset masih dikelola di memori selama sesi; belum menjadi upload persisten ke Firebase Storage.
- Refactor penuh seluruh layar ke pola MVVM/Repository belum dilakukan. Beberapa layar lain masih mengakses Firestore secara langsung.
- Penyimpanan offline lokal dengan Hive/Sqflite/SharedPreferences belum ditambahkan.
- Materi awal berisi pengantar/etika komunikasi dan pemahaman umum. Tidak ada bentuk gerakan BISINDO yang dibuat-buat. Tinjau materi bersama pengajar/komunitas Tuli sebelum dirilis sebagai bahan ajar final.

## Migrasi aman

Tombol **Siapkan 5 Modul Bawaan** membuat dokumen default bila belum tersedia dan mengisi subkoleksi materi/soal hanya bila subkoleksi itu kosong. Fungsi ini tidak menghapus atau mengganti konten yang sudah ada. Namun, tetap lakukan backup Firestore sebelum migrasi dan tinjau hasil setelah dijalankan.
