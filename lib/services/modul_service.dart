import 'package:cloud_firestore/cloud_firestore.dart';

class ModulService {
  ModulService({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _moduls =>
      _db.collection('moduls');

  /// Older module documents predate publication status and remain public.
  static bool isPublished(Map<String, dynamic> data) =>
      data['published'] != false;

  // READ: mengambil modul secara real-time
  Stream<QuerySnapshot<Map<String, dynamic>>> getModuls() {
    return _moduls.snapshots();
  }

  // CREATE: menambahkan modul baru
  Future<void> tambahModul({
    required String title,
    required String description,
  }) async {
    await _moduls.add({
      'title': title.trim(),
      'description': description.trim(),
      'published': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // UPDATE: memperbarui modul
  Future<void> ubahModul({
    required String id,
    required String title,
    required String description,
  }) async {
    await _moduls.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
    });
  }

  Future<void> ubahPublikasi({
    required String id,
    required bool published,
  }) async {
    await _moduls.doc(id).update({'published': published});
  }

  // DELETE: menghapus modul
  Future<void> hapusModul(String id) async {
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
  }
}
