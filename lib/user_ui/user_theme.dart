import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../text_theme_bridge.dart';

/// Sistem desain khusus halaman USER IsyaratKita.
///
/// File ini sengaja terpisah dari `lib/theme.dart` supaya tampilan ADMIN
/// (yang masih memakai `AppColors`/`AppText`) tidak ikut berubah.

/// Lebar maksimum konten agar tetap nyaman dibaca di layar lebar (Flutter Web).
const double kUserMaxWidth = 640;

/// Palet resmi IsyaratKita. Hanya lima warna identitas + satu warna error
/// fungsional. Warna teks sekunder adalah turunan transparansi dari teks utama,
/// bukan warna baru.
class UserColors {
  UserColors._();

  static const primary = Color(0xFF167C87); // Teal utama
  static const tint = Color(0xFFE0F5F3); // Teal lembut
  static const white = Color(0xFFFFFFFF); // Putih
  static const ink = Color(0xFF18343B); // Teks utama
  static const border = Color(0xFFDBE8E7); // Border

  /// Teks sekunder: teks utama pada opasitas ~72% di atas putih.
  static const body = Color(0xFF596D72);

  /// Hint / placeholder: teks utama pada opasitas ~58% di atas putih.
  static const muted = Color(0xFF74868A);

  /// Hanya untuk status error (validasi, tombol keluar).
  static const error = Color(0xFFB93838);
  static const errorBg = Color(0xFFFDF1F1);

  /// Latar belakang gelap di belakang dialog (teks utama @ 50%).
  static const scrim = Color(0x8018343B);
}

class UserRadius {
  UserRadius._();

  static const double field = 14;
  static const double button = 14;
  static const double card = 20;
  static const double dialog = 24;
}

/// Skala ukuran huruf USER. Ubah angka ini untuk memperbesar/memperkecil
/// seluruh teks di halaman USER sekaligus (1.0 = ukuran awal).
const double kUserFontScale = 0.92;

class UserText {
  UserText._();

  static TextStyle base({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    Color color = UserColors.ink,
    double? height,
    double? letterSpacing,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size * kUserFontScale,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle display({Color color = UserColors.ink}) => base(
        size: 28,
        weight: FontWeight.w800,
        color: color,
        height: 1.2,
        letterSpacing: -0.4,
      );

  static TextStyle title({Color color = UserColors.ink}) =>
      base(size: 22, weight: FontWeight.w700, color: color, height: 1.25);

  static TextStyle heading({Color color = UserColors.ink}) =>
      base(size: 18, weight: FontWeight.w700, color: color, height: 1.3);

  static TextStyle label({Color color = UserColors.ink}) =>
      base(size: 14, weight: FontWeight.w600, color: color);

  static TextStyle body({double size = 15, Color color = UserColors.body}) =>
      base(size: size, color: color, height: 1.55);

  static TextStyle caption({Color color = UserColors.body}) =>
      base(size: 13, color: color, height: 1.4);

  static TextStyle eyebrow({Color color = UserColors.primary}) => base(
        size: 11.5,
        weight: FontWeight.w700,
        color: color,
        letterSpacing: 0.8,
      );

  static TextStyle button({Color color = Colors.white}) =>
      base(size: 15, weight: FontWeight.w700, color: color);

  static TextStyle link({double size = 14}) =>
      base(size: size, weight: FontWeight.w700, color: UserColors.primary);
}

ThemeData buildUserTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: UserColors.primary,
    brightness: Brightness.light,
  ).copyWith(
    primary: UserColors.primary,
    onPrimary: Colors.white,
    primaryContainer: UserColors.tint,
    onPrimaryContainer: UserColors.primary,
    surface: Colors.white,
    onSurface: UserColors.ink,
    outline: UserColors.border,
    error: UserColors.error,
  );

  final textTheme = GoogleFonts.plusJakartaSansTextTheme().apply(
    bodyColor: UserColors.ink,
    displayColor: UserColors.ink,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.white,
    canvasColor: Colors.white,
    textTheme: toMaterialUiTextTheme(textTheme),
    splashFactory: InkRipple.splashFactory,
    highlightColor: Colors.transparent,
    dividerColor: UserColors.border,
    dividerTheme: const DividerThemeData(
      color: UserColors.border,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: UserColors.primary,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: UserColors.primary,
      selectionColor: UserColors.primary.withValues(alpha: 0.2),
      selectionHandleColor: UserColors.primary,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: UserColors.primary),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: UserColors.ink,
      contentTextStyle: UserText.base(size: 14, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Tema USER yang dibuat sekali lalu dipakai ulang oleh semua halaman USER.
final ThemeData userTheme = buildUserTheme();
