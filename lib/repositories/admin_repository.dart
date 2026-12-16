import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/migrasi_result.dart';
import '../models/modul_counts.dart';
import '../services/migrasi_modul_service.dart';
import 'firebase_guard.dart';

/// Statistik dan penyiapan data untuk dashboard admin.
abstract class AdminRepository {
  /// Jumlah materi dan soal sebuah modul.
  Future<ModulCounts> hitungIsi(String modulId);

  /// Menyiapkan lima modul bawaan tanpa menimpa konten yang sudah ada.
  Future<MigrasiModulResult> siapkanModulBawaan();
}

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  @override
  Future<ModulCounts> hitungIsi(String modulId) => guardFuture<ModulCounts>(() async {
        final ref = _db.collection('moduls').doc(modulId);
        final r = await Future.wait([
          ref.collection('materi').count().get(),
          ref.collection('soal').count().get(),
        ]);
        return ModulCounts(r[0].count ?? 0, r[1].count ?? 0);
      });

  @override
  Future<MigrasiModulResult> siapkanModulBawaan() => guardFuture<MigrasiModulResult>(
        () => MigrasiModulService(db: _db).migrasiModulBawaan(),
      );
}
