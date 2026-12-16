import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/migrasi_result.dart';
import '../../models/modul.dart';
import '../../repositories/admin_modul_repository.dart';
import '../../repositories/admin_repository.dart';
import '../../repositories/modul_repository.dart';
import '../load_status.dart';

/// Daftar semua modul (termasuk draft) dan aksi admin padanya.
class AdminModulViewModel extends ChangeNotifier {
  AdminModulViewModel({
    required ModulRepository moduls,
    required AdminModulRepository admin,
    required AdminRepository tools,
  })  : _moduls = moduls,
        _admin = admin,
        _tools = tools;

  final ModulRepository _moduls;
  final AdminModulRepository _admin;
  final AdminRepository _tools;

  StreamSubscription<List<Modul>>? _sub;
  List<Modul>? _list;
  bool _error = false;
  bool _disposed = false;

  List<Modul> get moduls => _list ?? const [];

  LoadStatus get status {
    if (_list != null) return _list!.isEmpty ? LoadStatus.empty : LoadStatus.data;
    return _error ? LoadStatus.error : LoadStatus.loading;
  }

  /// Gagal memuat (daftar lama, bila ada, tetap ditampilkan).
  bool get hasError => _error;

  /// Mulai berlangganan. Aman dipanggil berulang.
  void start() {
    if (_sub != null) return;
    _error = false;
    _sub = _moduls.watchAllModuls().listen(
      (list) {
        _list = list;
        _error = false;
        notifyListeners();
      },
      onError: (_) {
        _error = true;
        _sub?.cancel();
        _sub = null;
        notifyListeners();
      },
    );
  }

  /// Berlangganan ulang setelah gagal.
  void retry() {
    _sub?.cancel();
    _sub = null;
    start();
  }

  Future<void> tambah({
    required String title,
    required String description,
    String? coverAsset,
  }) =>
      _admin.tambahModul(
        title: title,
        description: description,
        coverAsset: coverAsset,
      );

  Future<void> ubah({
    required String id,
    required String title,
    required String description,
    String? coverAsset,
  }) =>
      _admin.ubahModul(
        id: id,
        title: title,
        description: description,
        coverAsset: coverAsset,
      );

  Future<void> setPublished(String id, bool published) =>
      _admin.setPublished(id, published);

  Future<void> hapus(String id) => _admin.hapusModul(id);

  Future<MigrasiModulResult> siapkanModulBawaan() =>
      _tools.siapkanModulBawaan();

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
