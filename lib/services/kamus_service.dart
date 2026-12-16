import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../admin/admin_data.dart';
import 'module_media.dart';

class KamusService {
  static StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  static CollectionReference<Map<String, dynamic>> get _kamus =>
      FirebaseFirestore.instance.collection('kamus');

  static String _id(String key) =>
      key.length == 1 ? key.toUpperCase() : key.toLowerCase();

  static void mulai() {
    try {
      _sub ??= _kamus.snapshots().listen(
        (s) => adminStore.terapkanKamus(s.docs.map((d) => d.data())),
        onError: (e) {
          debugPrint('Gagal memuat kamus: $e');
          _sub?.cancel();
          _sub = null;
        },
      );
    } catch (e) {
      debugPrint('Kamus online tidak tersedia: $e');
    }
  }

  static Future<void> simpan(String key, Uint8List bytes, {String? keyLama}) {
    final batch = FirebaseFirestore.instance.batch();
    if (keyLama != null && _id(keyLama) != _id(key)) {
      batch.delete(_kamus.doc(_id(keyLama)));
    }
    batch.set(_kamus.doc(_id(key)), {
      'key': key,
      'image': encodeModuleImage(bytes),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return batch.commit();
  }

  static Future<void> hapus(String key) => _kamus.doc(_id(key)).delete();
}
