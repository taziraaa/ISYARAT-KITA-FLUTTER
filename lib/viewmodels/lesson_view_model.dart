import '../models/materi.dart';
import '../models/modul.dart';
import '../repositories/modul_repository.dart';
import 'load_status.dart';
import 'stream_view_model.dart';

/// Isi satu modul: judul/deskripsi dan daftar materi.
class LessonViewModel extends SafeNotifier {
  LessonViewModel({required String modulId, required ModulRepository moduls}) {
    listenTo<Modul?>(moduls.watchModul(modulId), (m) {
      _modul = m;
      _modulLoaded = true;
      _modulError = false;
      notifyListeners();
    }, (_) {
      _modulError = true;
      notifyListeners();
    });
    listenTo<DaftarMateri>(moduls.watchMateri(modulId), (d) {
      _materi = d;
      _materiError = null;
      notifyListeners();
    }, (e) {
      _materiError = e.toString();
      notifyListeners();
    });
  }

  Modul? _modul;
  bool _modulLoaded = false;
  bool _modulError = false;
  DaftarMateri? _materi;
  String? _materiError;

  Modul? get modul => _modul;
  DaftarMateri? get materi => _materi;
  String? get materiError => _materiError;

  bool get modulError => _modulError;
  bool get modulMissing => _modulLoaded && _modul == null;
  bool get notPublished => _modul != null && !_modul!.published;

  LoadStatus get status {
    if (_modulError || _materiError != null) return LoadStatus.error;
    if (!_modulLoaded || _materi == null) return LoadStatus.loading;
    if (_modul == null || !_modul!.published) return LoadStatus.empty;
    return _materi!.items.isEmpty ? LoadStatus.empty : LoadStatus.data;
  }
}
