import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

enum ToastKind { success, error, info }

class AdminToast {
  /// [bottomInset] = jarak dari dasar layar. Naikkan jadi 96 saat nav kapsul
  /// sudah ada (Langkah 2).
  static void show(
    BuildContext context,
    String message, {
    ToastKind kind = ToastKind.success,
    double bottomInset = 16,
  }) {
    final (IconData icon, Color color) = switch (kind) {
      ToastKind.success => (Icons.check_circle_outline, AdminColors.safe),
      ToastKind.error => (Icons.error_outline, const Color(0xFFFFB4B6)),
      ToastKind.info => (Icons.info_outline, Colors.white),
    };
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AdminColors.ink,
      margin: EdgeInsets.fromLTRB(20, 0, 20, bottomInset),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      duration: Duration(seconds: kind == ToastKind.error ? 5 : 3),
      content: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message,
                style: AppText.base(size: 14, color: Colors.white)),
          ),
        ],
      ),
    ));
  }
}
