import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class ConfirmDialog {
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = true,
    IconData? icon,
  }) async {
    final accent = destructive ? AdminColors.dangerStrong : AdminColors.primary;
    final r = await showDialog<bool>(
      context: context,
      barrierColor: AdminColors.scrim,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: destructive ? AdminColors.dangerBg : AdminColors.tint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon ??
                      (destructive ? Icons.delete_outline : Icons.info_outline),
                  color: accent,
                ),
              ),
              const SizedBox(height: 16),
              Text(title, style: AdminText.sheetTitle()),
              const SizedBox(height: 8),
              Text(message, style: AppText.bodyText()),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(confirmLabel, style: AppText.button()),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AdminColors.border),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text('Batal',
                      style: AppText.button(color: AdminColors.ink)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return r ?? false;
  }
}
