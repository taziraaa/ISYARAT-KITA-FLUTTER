import 'package:cloud_firestore/cloud_firestore.dart';

import '../admin/admin_data.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'module_media.dart';
import 'modul_service.dart';

class ModulDetailService {
  ModulDetailService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  int _orderOf(Map<String, dynamic> data, String id, String prefix) {
    final order = data['order'];
    if (order is num) return order.toInt();
    final match = RegExp(
      '(?:${RegExp.escape(prefix)}-)?(\\d+)\$',
    ).firstMatch(id);
    return match == null ? 9999 : int.parse(match.group(1)!);
  }

  // Mengambil detail materi dan kuis dari Firestore
  Future<Modul> ambilModul(String modulId) async {
    final modulRef = _db.collection('moduls').doc(modulId);

    final modulDoc = await modulRef.get();

    if (!modulDoc.exists) {
      throw Exception('Modul tidak ditemukan');
    }

    final data = modulDoc.data()!;

    final modul = Modul(
      data['title']?.toString() ?? '',
      coverAsset: data['coverAsset']?.toString(),
    );

    final materiSnapshot = await modulRef.collection('materi').get();
    final materiDocs = [...materiSnapshot.docs]
      ..sort((a, b) => _orderOf(a.data(), a.id, 'materi').compareTo(
            _orderOf(b.data(), b.id, 'materi'),
          ));

    for (final doc in materiDocs) {
      final item = doc.data();

      modul.materi.add(
        Materi(
          item['title']?.toString() ?? '',
          item['body']?.toString() ?? '',
          assetPath: item['assetPath']?.toString(),
          images: decodeModuleImages(item['images']),
          youtubeUrl: item['youtubeUrl']?.toString(),
        ),
      );
    }

    final soalSnapshot = await modulRef.collection('soal').get();
    final soalDocs = [...soalSnapshot.docs]
      ..sort((a, b) => _orderOf(a.data(), a.id, 'soal').compareTo(
            _orderOf(b.data(), b.id, 'soal'),
          ));

    for (final doc in soalDocs) {
      final item = doc.data();

      final pilihan = List<String>.from(
        item['options'] ?? <String>[],
      );

      modul.quiz.add(
        Question(
          item['text']?.toString() ?? '',
          [
            for (final jawaban in pilihan) Option(jawaban),
          ],
          image: decodeModuleImage(item['image']),
          correct: (item['correct'] as num?)?.toInt() ?? 0,
        ),
      );
    }

    return modul;
  }

  // Menyimpan judul, teks materi, dan soal
  Future<void> simpanModul(
    String modulId,
    Modul modul,
  ) async {
    final judul = modul.title.trim();

    if (judul.isEmpty || judul.length > 100) {
      throw ModulValidationException(
        'Judul modul harus berisi 1–100 karakter.',
      );
    }

    for (var i = 0; i < modul.materi.length; i++) {
      final m = modul.materi[i];
      final no = i + 1;
      if (m.title.trim().isEmpty) {
        throw ModulValidationException('Materi $no: judul belum diisi.');
      }
      if (m.title.length > 200) {
        throw ModulValidationException(
          'Materi $no: judul maksimal 200 karakter.',
        );
      }
      if (m.body.length > 10000) {
        throw ModulValidationException(
          'Materi $no: isi maksimal 10.000 karakter.',
        );
      }
      if (m.images.length > 2) {
        throw ModulValidationException('Materi $no: maksimal dua gambar.');
      }
      if (m.videos.isNotEmpty) {
        throw ModulValidationException(
          'Materi $no: video unggahan tidak didukung. '
          'Gunakan media bawaan atau link YouTube.',
        );
      }
      final url = m.youtubeUrl?.trim() ?? '';
      if (url.isNotEmpty &&
          YoutubePlayerController.convertUrlToId(url) == null) {
        throw ModulValidationException(
          'Materi $no: link YouTube tidak valid.',
        );
      }
    }

    for (var i = 0; i < modul.quiz.length; i++) {
      final q = modul.quiz[i];
      final no = i + 1;
      if (q.text.trim().isEmpty) {
        throw ModulValidationException('Soal $no: pertanyaan belum diisi.');
      }
      if (q.text.length > 1000) {
        throw ModulValidationException(
          'Soal $no: pertanyaan maksimal 1000 karakter.',
        );
      }
      if (q.options.length != 4) {
        throw ModulValidationException(
          'Soal $no: harus ada 4 pilihan jawaban.',
        );
      }
      for (var k = 0; k < q.options.length; k++) {
        final huruf = String.fromCharCode(65 + k);
        final teks = q.options[k].text;
        if (teks.trim().isEmpty) {
          throw ModulValidationException(
            'Soal $no: pilihan $huruf belum diisi.',
          );
        }
        if (teks.length > 500) {
          throw ModulValidationException(
            'Soal $no: pilihan $huruf maksimal 500 karakter.',
          );
        }
        if (q.options[k].image != null) {
          throw ModulValidationException(
            'Soal $no: pilihan jawaban tidak boleh berisi gambar. '
            'Gunakan gambar pada pertanyaan.',
          );
        }
      }
      if (q.correct < 0 || q.correct >= q.options.length) {
        throw ModulValidationException(
          'Soal $no: jawaban benar belum dipilih.',
        );
      }
    }

    if (modul.cover != null) {
      throw ModulValidationException(
        'Gambar sampul unggahan tidak didukung. Pilih ilustrasi bawaan.',
      );
    }

    final modulRef = _db.collection('moduls').doc(modulId);

    final materiRef = modulRef.collection('materi');
    final soalRef = modulRef.collection('soal');

    final materiLama = await materiRef.get();
    final soalLama = await soalRef.get();

    // Menjaga jumlah operasi dalam batas batch
    final operasi = 1 +
        materiLama.docs.length +
        soalLama.docs.length +
        modul.materi.length +
        modul.quiz.length;

    if (operasi > 400) {
      throw ModulValidationException(
        'Data terlalu banyak untuk satu kali penyimpanan. '
        'Kurangi jumlah materi atau soal.',
      );
    }

    final batch = _db.batch();

    // Hanya ubah title, jangan menimpa createdAt
    batch.update(modulRef, {
      'title': judul,
      'coverAsset':
          (modul.coverAsset == null || modul.coverAsset!.trim().isEmpty)
              ? FieldValue.delete()
              : modul.coverAsset!.trim(),
    });

    // Hapus subdokumen lama
    for (final doc in materiLama.docs) {
      batch.delete(doc.reference);
    }

    for (final doc in soalLama.docs) {
      batch.delete(doc.reference);
    }

    // Simpan materi sesuai urutan
    for (var i = 0; i < modul.materi.length; i++) {
      final m = modul.materi[i];

      final id = 'materi-${(i + 1).toString().padLeft(2, '0')}';

      final materiData = <String, dynamic>{
        'title': m.title.trim(),
        'body': m.body.trim(),
        'images': m.images.map(encodeModuleImage).toList(),
        'order': i + 1,
      };
      if (m.assetPath != null && m.assetPath!.trim().isNotEmpty) {
        materiData['assetPath'] = m.assetPath!.trim();
      }
      if (m.youtubeUrl != null && m.youtubeUrl!.trim().isNotEmpty) {
        materiData['youtubeUrl'] = m.youtubeUrl!.trim();
      }
      batch.set(materiRef.doc(id), materiData);
    }

    // Simpan soal sesuai urutan
    for (var i = 0; i < modul.quiz.length; i++) {
      final q = modul.quiz[i];

      final id = 'soal-${(i + 1).toString().padLeft(2, '0')}';

      batch.set(soalRef.doc(id), {
        'text': q.text.trim(),
        'image': q.image == null ? null : encodeModuleImage(q.image!),
        'options': [
          for (final o in q.options) o.text.trim(),
        ],
        'correct': q.correct,
        'order': i + 1,
      });
    }

    await batch.commit();
  }
}
