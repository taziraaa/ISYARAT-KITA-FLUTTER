import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/migrasi_result.dart';

class _ModulMeta {
  const _ModulMeta(this.number, this.title, this.subtitle);

  final int number;
  final String title;
  final String subtitle;
}

const _modules = <_ModulMeta>[
  _ModulMeta(1, 'Pengenalan Abjad A–Z', '26 huruf • 3 materi'),
  _ModulMeta(2, 'Kosa Kata & Sapaan Dasar', 'Sapaan sehari-hari • 3 materi'),
  _ModulMeta(3, 'Angka & Waktu', 'Angka, hari, dan waktu • 3 materi'),
  _ModulMeta(4, 'Hubungan Keluarga', 'Keluarga dan teman • 3 materi'),
  _ModulMeta(5, 'Percakapan Sederhana', 'Percakapan sehari-hari • 3 materi'),
];

/// Menyiapkan lima modul awal. Konten hanya ditambahkan jika subkoleksinya
/// masih kosong; materi/kuis yang sudah dikelola admin tidak ditimpa.
class MigrasiModulService {
  MigrasiModulService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  Future<MigrasiModulResult> migrasiModulBawaan() async {
    var modulBaru = 0;
    var materiBaru = 0;
    var soalBaru = 0;
    final collection = _db.collection('moduls');

    for (final modul in _modules) {
      final number = modul.number;
      final seed = _seedContent[number];
      if (seed == null) continue;

      final id = 'modul-${number.toString().padLeft(2, '0')}';
      final document = collection.doc(id);
      final snapshot = await document.get();

      if (!snapshot.exists) {
        await document.set({
          'title': modul.title,
          'description': modul.subtitle,
          'coverAsset': seed.coverAsset,
          'order': number,
          'createdAt': FieldValue.serverTimestamp(),
        });
        modulBaru++;
      } else {
        // Lengkapi metadata yang kosong saja, jangan mengubah judul/deskripsi
        // atau gambar pilihan admin yang sudah tersimpan.
        final data = snapshot.data() ?? <String, dynamic>{};
        final update = <String, dynamic>{};
        if ((data['title'] ?? '').toString().trim().isEmpty) {
          update['title'] = modul.title;
        }
        if ((data['description'] ?? '').toString().trim().isEmpty) {
          update['description'] = modul.subtitle;
        }
        if ((data['coverAsset'] ?? '').toString().trim().isEmpty) {
          update['coverAsset'] = seed.coverAsset;
        }
        if (data['order'] == null) update['order'] = number;
        if (update.isNotEmpty) await document.update(update);
      }

      final materiRef = document.collection('materi');
      final materiExisting = await materiRef.limit(1).get();
      if (materiExisting.docs.isEmpty) {
        final batch = _db.batch();
        for (var i = 0; i < seed.materi.length; i++) {
          final item = seed.materi[i];
          batch.set(
            materiRef.doc('materi-${(i + 1).toString().padLeft(2, '0')}'),
            {
              'title': item.title,
              'body': item.body,
              'assetPath': item.assetPath,
              'order': i + 1,
            },
          );
        }
        await batch.commit();
        materiBaru += seed.materi.length;
      }

      final soalRef = document.collection('soal');
      final soalExisting = await soalRef.limit(1).get();
      if (soalExisting.docs.isEmpty) {
        final batch = _db.batch();
        for (var i = 0; i < seed.soal.length; i++) {
          final item = seed.soal[i];
          batch.set(
            soalRef.doc('soal-${(i + 1).toString().padLeft(2, '0')}'),
            {
              'text': item.text,
              'options': item.options,
              'correct': item.correct,
              'order': i + 1,
            },
          );
        }
        await batch.commit();
        soalBaru += seed.soal.length;
      }
    }

    return MigrasiModulResult(
      modulBaru: modulBaru,
      materiBaru: materiBaru,
      soalBaru: soalBaru,
    );
  }
}

class _SeedMaterial {
  final String title;
  final String body;
  final String assetPath;
  const _SeedMaterial(this.title, this.body, this.assetPath);
}

class _SeedQuestion {
  final String text;
  final List<String> options;
  final int correct;
  const _SeedQuestion(this.text, this.options, this.correct);
}

class _SeedModule {
  final String coverAsset;
  final List<_SeedMaterial> materi;
  final List<_SeedQuestion> soal;
  const _SeedModule(this.coverAsset, this.materi, this.soal);
}

const _seedContent = <int, _SeedModule>{
  1: _SeedModule(
    'assets/modules/modul_01_abjad.png',
    [
      _SeedMaterial(
        'Mengenal BISINDO',
        'BISINDO adalah Bahasa Isyarat Indonesia yang digunakan dalam komunikasi sehari-hari oleh banyak komunitas Tuli di Indonesia. Bahasa isyarat bukan sekadar gerakan tangan; makna juga dapat dibentuk oleh ekspresi wajah, gerak tubuh, arah, dan ruang. Setiap bahasa isyarat memiliki kaidah bahasanya sendiri.',
        'assets/modules/modul_01_abjad.png',
      ),
      _SeedMaterial(
        'Mengenal abjad dan ejaan jari',
        'Ejaan jari dapat membantu menyampaikan nama orang, nama tempat, singkatan, atau istilah yang belum diketahui lawan bicara. Pelajari bentuk setiap huruf dari materi visual yang sudah diperiksa oleh pengajar atau komunitas Tuli. Jangan menebak bentuk isyarat hanya dari huruf tertulis.',
        'assets/modules/modul_01_abjad.png',
      ),
      _SeedMaterial(
        'Cara belajar yang baik',
        'Belajar secara bertahap: amati contoh, perhatikan konteks, tirukan hanya setelah mendapat contoh yang benar, lalu minta umpan balik. Variasi isyarat dapat ditemukan di wilayah atau komunitas yang berbeda. Hormati variasi tersebut dan gunakan sumber belajar yang jelas.',
        'assets/modules/modul_01_abjad.png',
      ),
      _SeedMaterial(
          'Latihan ejaan nama',
          'Tuliskan nama pendek, lalu pelajari setiap huruf melalui kamus visual. Berlatih perlahan dan beri jeda antarhuruf. Minta pasangan latihan mengulang nama yang diterima.',
          'assets/modules/modul_01_abjad.png'),
    ],
    [
      _SeedQuestion(
          'Apa kepanjangan BISINDO?',
          [
            'Bahasa Isyarat Indonesia',
            'Bahasa Indonesia Isyarat',
            'Bina Isyarat Indonesia',
            'Bahasa Isyarat Internasional'
          ],
          0),
      _SeedQuestion(
          'Bahasa isyarat menyampaikan makna melalui ...',
          [
            'Tangan saja',
            'Tangan, ekspresi wajah, tubuh, dan ruang',
            'Tulisan saja',
            'Suara dan nada saja'
          ],
          1),
      _SeedQuestion(
          'Ejaan jari paling berguna untuk ...',
          [
            'Menggantikan semua percakapan',
            'Menyampaikan nama atau istilah tertentu',
            'Menentukan nilai kuis',
            'Mengukur kecepatan bicara'
          ],
          1),
      _SeedQuestion(
          'Apa yang sebaiknya dilakukan saat mempelajari bentuk isyarat baru?',
          [
            'Menebak dari bentuk huruf',
            'Mengikuti sumber visual yang tervalidasi',
            'Membuat bentuk sendiri lalu menganggapnya benar',
            'Mengabaikan konteks'
          ],
          1),
      _SeedQuestion(
          'Mengapa variasi daerah perlu dihormati?',
          [
            'Karena semua daerah harus sama',
            'Karena bahasa isyarat dapat memiliki variasi komunitas',
            'Karena isyarat tidak memiliki aturan',
            'Karena setiap orang harus membuat isyarat sendiri'
          ],
          1),
      _SeedQuestion(
          'Apa yang membantu memastikan ejaan nama diterima dengan benar?',
          [
            'Meminta pasangan mengulang nama',
            'Mempercepat semua gerakan',
            'Menghilangkan huruf terakhir',
            'Mengabaikan respons'
          ],
          0),
    ],
  ),
  2: _SeedModule(
    'assets/modules/modul_02_sapaan.png',
    [
      _SeedMaterial(
        'Kosakata dan konteks',
        'Kosakata dipahami melalui makna dan situasi penggunaannya. Saat belajar sapaan, perhatikan siapa lawan bicara, tujuan komunikasi, dan suasana percakapan. Satu ungkapan dapat digunakan dalam konteks yang berbeda, jadi jangan hanya menghafal daftar kata.',
        'assets/modules/modul_02_sapaan.png',
      ),
      _SeedMaterial(
        'Memulai percakapan dengan sopan',
        'Sebelum memulai percakapan, pastikan lawan bicara dapat melihatmu. Dapatkan perhatian dengan cara yang sopan dan sesuai situasi, lalu mulai dengan sapaan. Hindari menarik atau menyentuh seseorang tanpa persetujuan.',
        'assets/modules/modul_02_sapaan.png',
      ),
      _SeedMaterial(
        'Memahami variasi ungkapan',
        'Ungkapan dan bentuk bahasa isyarat dapat berbeda menurut daerah maupun komunitas. Gunakan kamus atau video yang mencantumkan sumber, dan tanyakan kepada pengguna BISINDO ketika kamu ragu. Tujuan belajar adalah membangun komunikasi yang saling menghormati.',
        'assets/modules/modul_02_sapaan.png',
      ),
      _SeedMaterial(
          'Latihan sapaan',
          'Berlatih berpasangan: satu orang membuka percakapan, orang lain membalas. Tukar peran setelah selesai agar keduanya berlatih memulai dan merespons.',
          'assets/modules/modul_02_sapaan.png'),
    ],
    [
      _SeedQuestion(
          'Hal utama yang perlu diperhatikan saat memilih sapaan adalah ...',
          [
            'Konteks dan lawan bicara',
            'Warna pakaian',
            'Merek telepon',
            'Panjang kalimat'
          ],
          0),
      _SeedQuestion(
          'Sebelum memulai percakapan dengan pengguna bahasa isyarat, sebaiknya ...',
          [
            'Langsung berbicara sambil membelakangi',
            'Pastikan perhatian dan pandangan lawan bicara',
            'Menarik tangannya',
            'Berteriak dari jauh'
          ],
          1),
      _SeedQuestion(
          'Jika menemukan variasi isyarat yang berbeda, tindakan tepat adalah ...',
          [
            'Menyatakan salah tanpa bertanya',
            'Menghormati variasi dan memeriksa sumber',
            'Menghapus semua variasi',
            'Mengarang bentuk baru'
          ],
          1),
      _SeedQuestion(
          'Mengapa kosakata perlu dipelajari bersama konteks?',
          [
            'Agar hanya hafal ejaan',
            'Agar memahami kapan ungkapan digunakan',
            'Agar tidak perlu berlatih',
            'Agar semua kata memiliki satu arti'
          ],
          1),
      _SeedQuestion(
          'Cara meminta perhatian yang baik adalah ...',
          [
            'Menyentuh sembarang orang dengan paksa',
            'Melakukan cara yang sopan dan sesuai situasi',
            'Mematikan lampu ruangan',
            'Berbicara sambil pergi'
          ],
          1),
      _SeedQuestion(
          'Mengapa peran ditukar saat latihan sapaan?',
          [
            'Agar kedua peserta berlatih memulai dan merespons',
            'Agar hanya satu peserta belajar',
            'Agar tidak perlu membalas',
            'Agar latihan tanpa lawan bicara'
          ],
          0),
    ],
  ),
  3: _SeedModule(
    'assets/modules/modul_03_angka_waktu.png',
    [
      _SeedMaterial(
        'Mengenal angka dalam komunikasi',
        'Angka digunakan untuk menyampaikan jumlah, nomor, usia, harga, dan informasi lain. Saat berlatih, tentukan dahulu konteks angka yang ingin disampaikan. Perhatikan contoh visual dari sumber BISINDO tepercaya sebelum mempraktikkan bentuk isyaratnya.',
        'assets/modules/modul_03_angka_waktu.png',
      ),
      _SeedMaterial(
        'Hari, tanggal, dan waktu',
        'Informasi waktu dapat berkaitan dengan jam, hari, tanggal, bulan, atau durasi. Agar tidak salah paham, sampaikan konteks dengan jelas dan konfirmasi kembali jadwal yang disepakati. Gunakan kalender atau catatan sebagai alat bantu bila diperlukan.',
        'assets/modules/modul_03_angka_waktu.png',
      ),
      _SeedMaterial(
        'Latihan memahami informasi angka',
        'Mulailah dari contoh sederhana, seperti jumlah benda atau jadwal kegiatan. Catat informasi yang diterima, lalu ulangi inti pesan untuk memastikan kesamaan pemahaman. Bentuk isyarat angka harus dipelajari dari contoh yang tervalidasi, bukan ditebak.',
        'assets/modules/modul_03_angka_waktu.png',
      ),
      _SeedMaterial(
          'Latihan jadwal',
          'Buat jadwal sederhana berisi hari, jam dan kegiatan. Sampaikan jadwal kepada pasangan, kemudian cocokkan ketiga informasi dengan catatan.',
          'assets/modules/modul_03_angka_waktu.png'),
    ],
    [
      _SeedQuestion(
          'Angka dapat digunakan untuk menyampaikan ...',
          ['Jumlah dan waktu', 'Warna suara', 'Aroma benda', 'Nada musik saja'],
          0),
      _SeedQuestion(
          'Informasi waktu dapat mencakup ...',
          [
            'Jam, hari, dan tanggal',
            'Nama warna',
            'Ukuran layar',
            'Jenis huruf'
          ],
          0),
      _SeedQuestion(
          'Jika jadwal yang diterima kurang jelas, sebaiknya ...',
          [
            'Menebak sendiri',
            'Mengonfirmasi kembali jadwal',
            'Mengabaikannya',
            'Mengubah jadwal tanpa memberi tahu'
          ],
          1),
      _SeedQuestion(
          'Apa alat bantu yang dapat membantu mengingat jadwal?',
          [
            'Kalender atau catatan',
            'Penggaris',
            'Kamera tanpa catatan',
            'Speaker'
          ],
          0),
      _SeedQuestion(
          'Bagaimana mempelajari bentuk isyarat angka?',
          [
            'Menebak bentuknya',
            'Mengikuti contoh visual yang tervalidasi',
            'Membuat aturan sendiri',
            'Menghafal angka tanpa konteks'
          ],
          1),
      _SeedQuestion(
          'Informasi apa yang dicocokkan dalam latihan jadwal?',
          [
            'Hari, jam dan kegiatan',
            'Warna, ukuran dan harga',
            'Nama, alamat dan usia',
            'Huruf, bentuk dan warna'
          ],
          0),
    ],
  ),
  4: _SeedModule(
    'assets/modules/modul_04_keluarga.png',
    [
      _SeedMaterial(
        'Kosakata hubungan keluarga',
        'Percakapan tentang keluarga dapat memuat hubungan seperti orang tua, anak, saudara, pasangan, dan kerabat. Pahami makna setiap istilah dan hubungan antaranggota keluarga. Gunakan contoh kosakata dari materi BISINDO yang sudah ditinjau oleh pengajar atau komunitas.',
        'assets/modules/modul_04_keluarga.png',
      ),
      _SeedMaterial(
        'Memperkenalkan orang terdekat',
        'Saat memperkenalkan anggota keluarga atau teman, sampaikan informasi seperlunya dan tetap jaga privasi orang lain. Nama diri atau nama orang dapat memerlukan ejaan jari apabila belum ada nama isyarat yang disepakati.',
        'assets/modules/modul_04_keluarga.png',
      ),
      _SeedMaterial(
        'Bercerita tentang keluarga dan teman',
        'Cerita sederhana dapat disusun dengan memperkenalkan orang, menjelaskan hubungan, lalu menyampaikan kegiatan atau informasi yang relevan. Gunakan urutan cerita yang jelas dan periksa apakah lawan bicara memahami maksudmu.',
        'assets/modules/modul_04_keluarga.png',
      ),
      _SeedMaterial(
          'Latihan hubungan',
          'Buat contoh keluarga fiktif. Perkenalkan dua orang dan jelaskan hubungan mereka tanpa memakai informasi pribadi orang nyata.',
          'assets/modules/modul_04_keluarga.png'),
    ],
    [
      _SeedQuestion(
          'Topik kosakata pada modul ini adalah ...',
          [
            'Hubungan keluarga dan teman',
            'Peralatan laboratorium',
            'Olahraga air',
            'Transportasi udara'
          ],
          0),
      _SeedQuestion(
          'Saat memperkenalkan anggota keluarga, kita sebaiknya ...',
          [
            'Menyampaikan informasi seperlunya dan menjaga privasi',
            'Menceritakan semua data pribadi',
            'Mengabaikan hubungan keluarga',
            'Menggunakan nama orang tanpa konteks'
          ],
          0),
      _SeedQuestion(
          'Nama seseorang yang belum diketahui nama isyaratnya dapat dibantu dengan ...',
          ['Ejaan jari', 'Tebakan', 'Gerakan acak', 'Menghindari percakapan'],
          0),
      _SeedQuestion(
          'Cerita sederhana lebih mudah dipahami jika ...',
          [
            'Urutannya jelas',
            'Semua informasi diacak',
            'Tidak ada konteks',
            'Disampaikan tanpa memperhatikan lawan bicara'
          ],
          0),
      _SeedQuestion(
          'Mengapa privasi orang lain perlu dijaga?',
          [
            'Agar komunikasi tetap menghormati orang tersebut',
            'Agar cerita menjadi lebih panjang',
            'Agar semua data dibagikan',
            'Agar tidak perlu berkomunikasi'
          ],
          0),
      _SeedQuestion(
          'Mengapa latihan menggunakan keluarga fiktif?',
          [
            'Untuk berlatih tanpa membagikan informasi pribadi orang nyata',
            'Untuk menghindari penjelasan hubungan',
            'Untuk menghapus semua nama',
            'Untuk mengganti semua isyarat'
          ],
          0),
    ],
  ),
  5: _SeedModule(
    'assets/modules/modul_05_percakapan.png',
    [
      _SeedMaterial(
        'Alur percakapan sederhana',
        'Percakapan dasar umumnya memiliki pembuka, isi, dan penutup. Mulailah dengan menarik perhatian secara sopan, sampaikan maksud secara ringkas, beri kesempatan lawan bicara merespons, lalu tutup percakapan dengan baik.',
        'assets/modules/modul_05_percakapan.png',
      ),
      _SeedMaterial(
        'Menjaga komunikasi dua arah',
        'Komunikasi yang baik berlangsung dua arah. Jaga posisi agar wajah dan gerak tubuh terlihat, perhatikan respons, dan jangan memotong giliran. Jika belum memahami pesan, sampaikan bahwa kamu perlu pengulangan atau penjelasan.',
        'assets/modules/modul_05_percakapan.png',
      ),
      _SeedMaterial(
        'Memastikan pesan dipahami',
        'Setelah menerima informasi penting, ulangi inti pesan dengan caramu sendiri atau ajukan pertanyaan konfirmasi. Jangan berpura-pura paham. Kesediaan untuk meminta klarifikasi membantu mengurangi salah pengertian.',
        'assets/modules/modul_05_percakapan.png',
      ),
      _SeedMaterial(
          'Latihan klarifikasi',
          'Berlatih menyampaikan pesan singkat tentang kegiatan. Pasangan mengulang inti pesan dan meminta penjelasan jika ada bagian yang belum jelas.',
          'assets/modules/modul_05_percakapan.png'),
    ],
    [
      _SeedQuestion(
          'Bagian umum dalam percakapan sederhana adalah ...',
          [
            'Pembuka, isi, dan penutup',
            'Judul, daftar isi, dan indeks',
            'Awal dan akhir tanpa isi',
            'Pertanyaan saja'
          ],
          0),
      _SeedQuestion(
          'Komunikasi dua arah berarti ...',
          [
            'Kedua pihak mendapat kesempatan menyampaikan pesan',
            'Hanya satu orang yang berbicara',
            'Pesan tidak perlu ditanggapi',
            'Percakapan harus selalu singkat'
          ],
          0),
      _SeedQuestion(
          'Jika belum memahami pesan, sebaiknya ...',
          [
            'Berpura-pura paham',
            'Meminta pengulangan atau klarifikasi',
            'Langsung mengakhiri percakapan',
            'Mengalihkan topik'
          ],
          1),
      _SeedQuestion(
          'Mengapa posisi wajah dan gerak tubuh perlu terlihat?',
          [
            'Mendukung komunikasi visual',
            'Agar terlihat formal saja',
            'Agar percakapan lebih cepat',
            'Karena suara menjadi lebih keras'
          ],
          0),
      _SeedQuestion(
          'Cara memastikan pesan penting dipahami adalah ...',
          [
            'Mengonfirmasi kembali inti pesan',
            'Mengabaikan detail',
            'Menebak maksud lawan bicara',
            'Mengganti topik'
          ],
          0),
      _SeedQuestion(
          'Apa yang dilakukan pasangan jika pesan belum jelas?',
          [
            'Meminta penjelasan',
            'Menebak tanpa konfirmasi',
            'Mengabaikan pesan',
            'Mengubah isi pesan'
          ],
          0),
    ],
  ),
};
