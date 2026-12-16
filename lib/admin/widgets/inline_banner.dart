import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';
import 'admin_button.dart';

enum BannerKind { error, warning, info }

class InlineBanner extends StatelessWidget {
  final BannerKind kind;
  final String? title;
  final String? message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  const InlineBanner({
    super.key,
    required this.kind,
    this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  }) : assert(title != null || message != null);

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color fg, IconData defIcon) = switch (kind) {
      BannerKind.error => (
          AdminColors.dangerBg,
          AdminColors.danger,
          AdminColors.dangerStrong,
          Icons.error_outline
        ),
      BannerKind.warning => (
          AdminColors.warnBg,
          AdminColors.warn,
          AdminColors.warnText,
          Icons.warning_amber_rounded
        ),
      BannerKind.info => (
          AdminColors.tint,
          AdminColors.tintBorder,
          AdminColors.primaryDark,
          Icons.info_outline
        ),
    };
    return Semantics(
      container: true,
      liveRegion: kind == BannerKind.error,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? defIcon, color: fg, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(title!,
                        style: AppText.base(
                            size: 14, weight: FontWeight.w700, color: fg)),
                  if (title != null && message != null)
                    const SizedBox(height: 2),
                  if (message != null)
                    Text(message!, style: AppText.base(size: 13, color: fg)),
                ],
              ),
            ),
            if (actionLabel != null) ...[
              const SizedBox(width: 12),
              AdminButton(actionLabel!,
                  compact: true, outline: true, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
