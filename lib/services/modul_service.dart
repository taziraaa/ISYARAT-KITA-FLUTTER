import 'package:cloud_firestore/cloud_firestore.dart';

/// Kesalahan validasi yang pesannya aman ditampilkan langsung ke admin.
class ModulValidationException implements Exception {
  final String message;
  ModulValidationException(this.message);

  @override
  String toString() => message;
}

/// Mengubah error teknis menjadi pesan yang mudah dipahami admin.
String pesanError(Object e) {
  if (e is ModulValidationException) return e.message;
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'Akun ini tidak punya izin admin untuk aksi tersebut.';
      case 'unavailable':
      case 'network-request-failed':
        return 'Koneksi internet bermasalah. Coba lagi.';
      case 'not-found':
        return 'Data tidak ditemukan. Mungkin sudah dihapus.';
    }
  }
  if (e is FormatException) return e.message;
  return 'Terjadi kesalahan. Coba lagi.';
}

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

  /// Satu dokumen modul secara real-time.
  Stream<DocumentSnapshot<Map<String, dynamic>>> watchModul(String id) {
    return _moduls.doc(id).snapshots();
  }

  /// Daftar materi sebuah modul; metadata disertakan agar UI tahu data
  /// berasal dari cache atau server.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchMateri(String modulId) {
    return _moduls
        .doc(modulId)
        .collection('materi')
        .snapshots(includeMetadataChanges: true);
  }

  // CREATE: menambahkan modul baru
  Future<void> tambahModul({
    required String title,
    required String description,
    String? coverAsset,
  }) async {
    final cover = coverAsset?.trim() ?? '';
    await _moduls.add({
      'title': title.trim(),
      'description': description.trim(),
      'published': false,
      'order': await _nextOrder(),
      'createdAt': FieldValue.serverTimestamp(),
      if (cover.isNotEmpty) 'coverAsset': cover,
    });
  }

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

  // UPDATE: memperbarui modul
  Future<void> ubahModul({
    required String id,
    required String title,
    required String description,
    String? coverAsset, // null = tidak diubah, '' = hapus
  }) async {
    await _moduls.doc(id).update({
      'title': title.trim(),
      'description': description.trim(),
      if (coverAsset != null)
        'coverAsset':
            coverAsset.trim().isEmpty ? FieldValue.delete() : coverAsset.trim(),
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
