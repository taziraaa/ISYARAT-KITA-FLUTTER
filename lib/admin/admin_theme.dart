import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class AdminColors {
  // Inti
  static const bg = Color(0xFFF3F7F7); // BARU: latar halaman
  static const surface = Colors.white;
  static const ink = AppColors.ink;
  static const inkMuted = AppColors.body;
  static const primary = AppColors.primary;
  static const primaryDark = Color(0xFF0F6670); // teks kecil di atas tint
  static const tint = AppColors.tint;
  static const tintBorder = AppColors.tintBorder;
  static const border = AppColors.border;
  static const field = AppColors.field;
  static const track = Color(0xFFD7E3E2); // trek toggle mati
  static const scrim = AppColors.scrim;

  // Status
  static const safe = Color(0xFF2FB36B);
  static const safeBg = Color(0xFFE8F7EE);
  static const safeText = Color(0xFF176F41);
  static const warn = Color(0xFFF2B01E);
  static const warnBg = Color(0xFFFFF6DD);
  static const warnText = Color(0xFF8A5A00);
  static const danger = Color(0xFFE5484D); // ikon dan garis saja
  static const dangerBg = Color(0xFFFDECEC);
  static const dangerStrong = Color(0xFFB93838); // teks / tombol merah
}

class AdminText {
  static TextStyle hero() =>
      AppText.base(size: 56, weight: FontWeight.w700, height: 1.0)
          .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
  static TextStyle stat() => AppText.base(size: 28, weight: FontWeight.w700)
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
  static TextStyle tabTitle() =>
      AppText.base(size: 28, weight: FontWeight.w700);
  static TextStyle sheetTitle() =>
      AppText.base(size: 22, weight: FontWeight.w600);
  static TextStyle cardTitle() =>
      AppText.base(size: 16, weight: FontWeight.w600);
  static TextStyle eyebrow({Color color = AdminColors.inkMuted}) =>
      AppText.eyebrow(color: color);
  static TextStyle caption() =>
      AppText.base(size: 13, color: AdminColors.inkMuted);
}

/// Tema yang hanya dipakai di area admin. Tema user tidak berubah.
ThemeData buildAdminTheme() {
  final base = buildTheme();
  return base.copyWith(
    scaffoldBackgroundColor: AdminColors.bg,
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: AdminColors.bg,
      surfaceTintColor: AdminColors.bg,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      modalBarrierColor: AdminColors.scrim,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AdminColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
