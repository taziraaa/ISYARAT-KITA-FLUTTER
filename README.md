# IsyaratKita — Flutter + Firebase

IsyaratKita adalah aplikasi pembelajaran BISINDO berbasis Flutter. Aplikasi mengambil daftar modul, materi, soal kuis, dan progres belajar dari Cloud Firestore, dengan autentikasi Firebase Authentication. Aset ilustrasi yang disertakan di aplikasi disimpan sebagai aset lokal Flutter.

Versi saat ini: **1.0.0+3** (Release Candidate 1, hanya Android).

## Arsitektur

Aplikasi memakai pola View, ViewModel, dan Repository dengan Provider:

- **View** (`lib/screens`, `lib/admin`, `lib/user_ui`) hanya menampilkan state.
- **ViewModel** (`lib/viewmodels`) mengatur state loading, data, kosong, dan error.
- **Repository** (`lib/repositories`) adalah satu-satunya akses ke Firestore dan Firebase Auth, dan menerjemahkan galat Firebase menjadi `AppException`.
- **Model** (`lib/models`) adalah kelas Dart murni tanpa import Firebase.

Aturan akses data ada di `firestore.rules` (dihubungkan lewat `firebase.json`). Role admin diatur lewat Firebase Console pada field `role` di dokumen `users/{uid}`; pendaftaran dari aplikasi hanya dapat membuat role `user`.

## Menjalankan proyek

1. Buka folder proyek ini di VS Code.
2. Pastikan Flutter dan Android SDK telah terpasang.
3. Jalankan `flutter pub get`.
4. Jalankan `flutter doctor -v` dan pastikan bagian Flutter serta Android toolchain sudah hijau.
5. Sambungkan perangkat Android dengan USB debugging aktif.
6. Jalankan `flutter devices`, lalu `flutter run -d <ID_PERANGKAT>`.

Jika `android/local.properties` tidak sesuai dengan lokasi Flutter/Android SDK di laptop, biarkan Flutter memperbaruinya lewat perintah Flutter atau sesuaikan path lokal tersebut. Jangan commit file `local.properties`.

## Menyiapkan konten awal Firestore

Masuk menggunakan akun admin, buka tab **Kelola Modul**, lalu tekan **Siapkan 5 Modul Bawaan**. Aksi ini akan:

- Membuat dokumen `modul-01` sampai `modul-05` jika belum ada.
- Mengisi 3 materi dan 5 soal pengantar per modul jika subkoleksi materi/soal masing-masing masih kosong.
- Menghubungkan ilustrasi lokal ke kartu modul dan bagian materi.
- Tidak menimpa materi atau soal yang sudah ada.

Jalankan aksi ini satu kali. Jika subkoleksi sebuah modul sudah berisi data, seluruh data di subkoleksi tersebut dipertahankan.

## Mengelola dan menerbitkan modul

- Admin dapat membuat modul, mengubah judul/deskripsi, menambah atau mengedit materi dan kuis, lalu menghapus modul. Data disimpan ke Firestore.
- Modul baru dibuat sebagai draft. Pilih **Publikasikan** pada menu modul agar tampil bagi user; modul yang dijadikan draft kembali tersembunyi.
- Dokumen modul lama tanpa field `published` tetap dianggap sudah dipublikasikan agar data yang ada tidak hilang dari daftar user.
- Editor materi dapat memilih ilustrasi lokal yang dibundel di `assets/modules/` serta video alfabet J, R, dan Y di `assets/images/`.
- Admin juga dapat memilih gambar dari galeri perangkat untuk materi, soal, dan aset kamus. Gambar diperkecil otomatis dan ukurannya dibatasi maksimal 300 KB. Upload video dari galeri belum tersedia.

## Isi dan aset

- `assets/images/` berisi aset alfabet A–Z dan video yang sudah ada sebelumnya.
- `assets/modules/` berisi ilustrasi topik untuk lima modul dan banner indeks alfabet Kamus.
- `assets/Logo/logo_mark.png` merupakan logo baru; ikon aplikasi Android di folder `android/app/src/main/res/mipmap-*` juga diperbarui.

Ilustrasi modul bersifat pendukung visual, bukan contoh bentuk gerakan BISINDO. Materi teks awal mengajarkan pengantar dan etika komunikasi; validasikan kosakata maupun bentuk isyarat spesifik bersama pengajar/komunitas Tuli sebelum menjadikannya materi instruksi final.

## Catatan pengujian

Setelah membuka proyek di laptop, jalankan:

```bash
flutter pub get
flutter analyze
flutter test --coverage
flutter test integration_test -d <ID_PERANGKAT>
flutter run -d <ID_PERANGKAT>
```

`flutter test` menjalankan unit dan widget test. `integration_test` menjalankan aplikasi di perangkat dengan Firestore dan autentikasi tiruan, sehingga tidak butuh akun Firebase.

Build Android menggunakan AGP 9.3.1, Gradle 9.5.0, Kotlin Gradle Plugin 2.4.20, serta compileSdk/targetSdk 36. Build dan tes perlu dijalankan pada laptop pengembang karena Android SDK, Firebase, dan perangkat fisik berada di lingkungan tersebut.

## Build rilis dan memasang APK

Build rilis memerlukan `android/key.properties` dan keystore lokal. Keduanya tidak disimpan di repository dan tidak boleh di-commit.

```bash
flutter build apk --release
flutter build appbundle --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk` dan `build/app/outputs/bundle/release/app-release.aab`. File `.aab` ditujukan untuk Play Store, bukan untuk dipasang langsung di perangkat.

Untuk memasang APK di Android: unduh `app-release.apk`, izinkan pemasangan dari sumber tidak dikenal bila diminta, lalu buka filenya. Jika perangkat masih memuat versi debug atau versi bertanda tangan lain, hapus aplikasinya terlebih dahulu. Aplikasi membutuhkan koneksi internet untuk daftar dan login.

Ukuran dan SHA-256 berkas rilis ada di `RELEASE_NOTES.md`.

Hasil pengujian Phase 4 ada di `docs/phase4/HASIL.md`, dan catatan rilis ada di `RELEASE_NOTES.md`.