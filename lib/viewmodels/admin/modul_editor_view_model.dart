import '../../models/modul_draft.dart';
import '../../repositories/admin_modul_repository.dart';

/// Memuat dan menyimpan satu modul lengkap di editor admin.
class ModulEditorViewModel {
  ModulEditorViewModel(this._repo);

  final AdminModulRepository _repo;

  Future<ModulDraft> load(String modulId) => _repo.ambilDraft(modulId);

  /// Melempar `ModulValidationException` bila isi tidak valid.
  Future<void> save(String modulId, ModulDraft draft) =>
      _repo.simpanDraft(modulId, draft);
}
