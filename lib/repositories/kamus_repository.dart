import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/kamus_entry.dart';
import '../services/module_media.dart';
import 'firebase_guard.dart';

/// Aset isyarat tambahan dari admin (`kamus/{id}`).
abstract class KamusRepository {
  /// Entri yang diunggah admin; entri tanpa gambar valid dilewati.
  Stream<List<KamusEntry>> watchOnline();

  /// Menyimpan gambar. Bila [keyLama] berbeda, dokumen lamanya dihapus.
  Future<void> simpan(String key, Uint8List bytes, {String? keyLama});

  Future<void> hapus(String key);
}

class FirestoreKamusRepository implements KamusRepository {
  FirestoreKamusRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _kamus =>
      _db.collection('kamus');

  static String _id(String key) =>
      key.length == 1 ? key.toUpperCase() : key.toLowerCase();

  @override
  Stream<List<KamusEntry>> watchOnline() => _kamus.snapshots().map((snap) {
        final entries = <KamusEntry>[];
        for (final doc in snap.docs) {
          final data = doc.data();
          final key = data['key']?.toString() ?? '';
          final bytes = decodeModuleImage(data['image']);
          if (key.isEmpty || bytes == null) continue;
          entries.add(KamusEntry(key, bytes: bytes));
        }
        return entries;
      }).guarded();

  @override
  Future<void> simpan(String key, Uint8List bytes, {String? keyLama}) {
    return guardFuture<void>(() {
      final batch = _db.batch();
      if (keyLama != null && _id(keyLama) != _id(key)) {
        batch.delete(_kamus.doc(_id(keyLama)));
      }
      batch.set(_kamus.doc(_id(key)), {
        'key': key,
        'image': encodeModuleImage(bytes),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return batch.commit();
    });
  }

  @override
  Future<void> hapus(String key) =>
      guardFuture<void>(() => _kamus.doc(_id(key)).delete());
}
