# IsyaratKita — Catatan Rilis (draf)

Versi proyek: `1.0.0+2`
Status: revisi sumber kode; belum dinyatakan sebagai Release Candidate.

## Perubahan dalam revisi ini

- Tab Modul user membaca daftar modul langsung dari Cloud Firestore; pintasan "Lihat Modul Online" dihapus.
- Navigasi admin diringkas menjadi Dashboard, Asset, dan Modul; pintasan Kelola Modul yang duplikat dan fitur Donasi di antarmuka admin dihapus.
- Disiapkan konten awal lima modul. Setiap modul memiliki tiga materi pengantar dan lima soal pilihan ganda yang dapat dimasukkan ke Firestore melalui menu admin.
- Sampul modul dan ilustrasi materi dapat menggunakan aset bawaan aplikasi.
- Logo aplikasi, palet warna, ilustrasi modul, dan banner Kamus diperbarui.
- Animasi transisi ditambahkan pada kartu modul, pilihan huruf Kamus, dan opsi jawaban kuis.
- Konfigurasi Android diselaraskan ke compileSdk/targetSdk 36 serta AGP 9.3.1, Gradle 9.5.0, Kotlin Gradle Plugin 2.4.20.

## Sebelum rilis

Tanggal build: belum dilakukan.
Ukuran APK/AAB: belum tersedia.
Hasil `flutter analyze`: belum dijalankan pada perangkat pengembang.
Hasil `flutter test`: belum dijalankan pada perangkat pengembang.
Uji manual di HP: perlu dilakukan setelah konten Firestore disiapkan.

## Catatan

Konten materi awal merupakan pengantar dan etika komunikasi, bukan panduan bentuk gerakan BISINDO. Validasi kosakata dan demonstrasi gerakan bersama pengajar atau komunitas Tuli sebelum materi dipakai sebagai bahan ajar final. Aset custom yang ditambahkan lewat tab Kelola Asset masih bersifat sementara dalam memori sesi; belum diunggah secara persisten ke Firebase Storage.
