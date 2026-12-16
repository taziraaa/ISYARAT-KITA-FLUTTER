// Jembatan sementara: google_fonts masih mengembalikan TextTheme dari
// package:flutter/material.dart, sedangkan ThemeData di material_ui meminta
// TextTheme dari material_ui. Hapus file ini setelah google_fonts mendukung
// material_ui langsung.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';

TextTheme toMaterialUiTextTheme(legacy.TextTheme t) => TextTheme(
      displayLarge: t.displayLarge,
      displayMedium: t.displayMedium,
      displaySmall: t.displaySmall,
      headlineLarge: t.headlineLarge,
      headlineMedium: t.headlineMedium,
      headlineSmall: t.headlineSmall,
      titleLarge: t.titleLarge,
      titleMedium: t.titleMedium,
      titleSmall: t.titleSmall,
      bodyLarge: t.bodyLarge,
      bodyMedium: t.bodyMedium,
      bodySmall: t.bodySmall,
      labelLarge: t.labelLarge,
      labelMedium: t.labelMedium,
      labelSmall: t.labelSmall,
    );
