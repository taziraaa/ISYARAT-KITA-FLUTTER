import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/materi.dart';
import '../models/modul.dart';
import 'firebase_guard.dart';

/// Membaca modul dan materi untuk pengguna maupun admin.
abstract class ModulRepository {
  /// Semua modul (termasuk draft), terurut.
  Stream<List<Modul>> watchAllModuls();

  /// Hanya modul yang sudah terbit, terurut.
  Stream<List<Modul>> watchPublishedModuls();

  /// Satu modul; `null` bila dokumen tidak ada.
  Stream<Modul?> watchModul(String id);

  /// Materi sebuah modul, terurut.
  Stream<DaftarMateri> watchMateri(String modulId);
}

class FirestoreModulRepository implements ModulRepository {
  FirestoreModulRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('moduls');

  @override
  Stream<List<Modul>> watchAllModuls() => _col.snapshots().map((snap) {
        final list = [
          for (final doc in snap.docs) Modul.fromMap(doc.id, doc.data()),
        ]..sort(Modul.compare);
        return list;
      }).guarded();

  @override
  Stream<List<Modul>> watchPublishedModuls() =>
      watchAllModuls().map((all) => all.where((m) => m.published).toList());

  @override
  Stream<Modul?> watchModul(String id) => _col.doc(id).snapshots().map((snap) {
        final data = snap.data();
        return data == null ? null : Modul.fromMap(snap.id, data);
      }).guarded();

  @override
  Stream<DaftarMateri> watchMateri(String modulId) => _col
          .doc(modulId)
          .collection('materi')
          .snapshots(includeMetadataChanges: true)
          .map((snap) {
        final items = [
          for (final doc in snap.docs) Materi.fromMap(doc.id, doc.data()),
        ]..sort((a, b) => a.order.compareTo(b.order));
        return DaftarMateri(items, fromCache: snap.metadata.isFromCache);
      }).guarded();
}
