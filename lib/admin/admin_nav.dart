import 'package:flutter/foundation.dart';

class AdminTab {
  static const dashboard = 0;
  static const modul = 1;
  static const asset = 2;
  static const akun = 3;
}

enum ModulFilter { semua, terbit, draft }

class AdminCommands {
  /// Diisi Dashboard; dibaca lalu dikosongkan oleh layar Modul.
  static final modulFilter = ValueNotifier<ModulFilter?>(null);

  /// Setiap kenaikan angka = minta layar Asset membuka sheet "Asset baru".
  static final openAssetSheet = ValueNotifier<int>(0);

  static void reviewDrafts() => modulFilter.value = ModulFilter.draft;
  static void newAsset() => openAssetSheet.value++;
}
