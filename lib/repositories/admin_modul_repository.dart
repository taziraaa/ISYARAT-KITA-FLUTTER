import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../models/app_exception.dart';
import '../models/materi.dart';
import '../models/modul_draft.dart';
import '../services/module_media.dart';
import 'firebase_guard.dart';

/// Operasi tulis admin pada modul, materi, dan soal.
abstract class AdminModulRepository {
  /// Membuat modul baru sebagai draft.
  Future<void> tambahModul({
    required String title,
    required String description,
    String? coverAsset,
  });

  /// [coverAsset]: `null` = tidak diubah, `''` = hapus sampul.
  Future<void> ubahModul({
    required String id,
    required String title,
    required String description,
    String? coverAsset,
  });

  Future<void> setPublished(String id, bool published);

  /// Menghapus modul beserta seluruh materi dan soalnya.
  Future<void> hapusModul(String id);

  /// Memuat modul lengkap (materi dan soal) untuk disunting.
  Future<ModulDraft> ambilDraft(String modulId);

  /// Memvalidasi lalu menyimpan judul, materi, dan soal.
  /// Melempar [ModulValidationException] bila isi tidak valid.
  Future<void> simpanDraft(String modulId, ModulDraft draft);
}

class FirestoreAdminModulRepository implements AdminModulRepository {
  FirestoreAdminModulRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _moduls =>
      _db.collection('moduls');

  @override
  Future<void> tambahModul({
    required String title,
    required String description,
    String? coverAsset,
  }) =>
      guardFuture<void>(() async {
        final cover = coverAsset?.trim() ?? '';
        await _moduls.add({
          'title': title.trim(),
          'description': description.trim(),
          'published': false,
          'order': await _nextOrder(),
          'createdAt': FieldValue.serverTimestamp(),
          if (cover.isNotEmpty) 'coverAsset': cover,
        });
      });

  /// Urutan berikutnya = order terbesar yang ada + 1. Modul lama tanpa field
  /// `order` memakai angka dari ID bawaan (modul-01 dst.); selain itu diabaikan.
  Future<int> _nextOrder() async {
    final snapshot = await _moduls.get();
    var highest = 0;
    for (final doc in snapshot.docs) {
      final order = doc.data()['order'];
      int? value;
      if (order is num) {
        value = order.toInt();
      } else {
        final match = RegExp(r'^modul-(\d+)$').firstMatch(doc.id);
        if (match != null) value = int.parse(match.group(1)!);
      }
      if (value != null && value > highest) highest = value;
    }
    return highest + 1;
  }

  @override
  Future<void> ubahModul({
    required String id,
    required String title,
    required String description,
    String? coverAsset,
  }) =>
      guardFuture<void>(() => _moduls.doc(id).update({
            'title': title.trim(),
            'description': description.trim(),
            if (coverAsset != null)
              'coverAsset': coverAsset.trim().isEmpty
                  ? FieldValue.delete()
                  : coverAsset.trim(),
          }));

  @override
  Future<void> setPublished(String id, bool published) =>
      guardFuture<void>(() => _moduls.doc(id).update({'published': published}));

  @override
  Future<void> hapusModul(String id) => guardFuture<void>(() async {
        final modulRef = _moduls.doc(id);
        final materi = await modulRef.collection('materi').get();
        final soal = await modulRef.collection('soal').get();
        final references = <DocumentReference<Map<String, dynamic>>>[
          for (final doc in materi.docs) doc.reference,
          for (final doc in soal.docs) doc.reference,
          modulRef,
        ];

        for (var start = 0; start < references.length; start += 500) {
          final batch = _db.batch();
          final end = (start + 500).clamp(0, references.length).toInt();
          for (final reference in references.sublist(start, end)) {
            batch.delete(reference);
          }
          await batch.commit();
        }
      });

  int _orderOf(Map<String, dynamic> data, String id, String prefix) =>
      Materi.orderFromData(data, id, prefix);

  @override
  Future<ModulDraft> ambilDraft(String modulId) => guardFuture<ModulDraft>(() async {
        final modulRef = _moduls.doc(modulId);
        final modulDoc = await modulRef.get();

        if (!modulDoc.exists) {
          throw const AppException('not-found', 'Modul tidak ditemukan');
        }

        final data = modulDoc.data()!;
        final modul = ModulDraft(
          data['title']?.toString() ?? '',
          coverAsset: data['coverAsset']?.toString(),
        );

        final materiSnapshot = await modulRef.collection('materi').get();
        final materiDocs = [...materiSnapshot.docs]..sort(
            (a, b) => _orderOf(a.data(), a.id, 'materi')
                .compareTo(_orderOf(b.data(), b.id, 'materi')),
          );

        for (final doc in materiDocs) {
          final item = doc.data();
          modul.materi.add(
            MateriDraft(
              item['title']?.toString() ?? '',
              item['body']?.toString() ?? '',
              assetPath: item['assetPath']?.toString(),
              images: decodeModuleImages(item['images']),
              youtubeUrl: item['youtubeUrl']?.toString(),
            ),
          );
        }

        final soalSnapshot = await modulRef.collection('soal').get();
        final soalDocs = [...soalSnapshot.docs]..sort(
            (a, b) => _orderOf(a.data(), a.id, 'soal')
                .compareTo(_orderOf(b.data(), b.id, 'soal')),
          );

        for (final doc in soalDocs) {
          final item = doc.data();
          final pilihan = List<String>.from(item['options'] ?? <String>[]);
          modul.quiz.add(
            SoalDraft(
              item['text']?.toString() ?? '',
              [for (final jawaban in pilihan) OptionDraft(jawaban)],
              image: decodeModuleImage(item['image']),
              correct: (item['correct'] as num?)?.toInt() ?? 0,
            ),
          );
        }

        return modul;
      });

  @override
  Future<void> simpanDraft(String modulId, ModulDraft modul) async {
    _validasi(modul);
    final judul = modul.title.trim();

    await guardFuture<void>(() async {
      final modulRef = _moduls.doc(modulId);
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
          'options': [for (final o in q.options) o.text.trim()],
          'correct': q.correct,
          'order': i + 1,
        });
      }

      await batch.commit();
    });
  }

  void _validasi(ModulDraft modul) {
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
  }
}
