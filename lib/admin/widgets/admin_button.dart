import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class AdminButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool outline;
  final bool compact;
  const AdminButton(
    this.label, {
    super.key,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.outline = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = outline ? AdminColors.primary : Colors.white;
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (icon != null)
          Icon(icon, size: 20, color: fg),
        if (loading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.button(color: fg)),
        ),
      ],
    );
    // saat memuat: tetap "aktif" secara visual, tetapi tidak melakukan apa pun
    final tap = loading ? () {} : onPressed;
    return SizedBox(
      height: compact ? 44 : 52,
      width: compact ? null : double.infinity,
      child: outline
          ? OutlinedButton(
              style: OutlinedButton.styleFrom(
                shape: shape,
                side: const BorderSide(color: AdminColors.primary, width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: tap,
              child: child,
            )
          : FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AdminColors.primary,
                shape: shape,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: tap,
              child: child,
            ),
    );
  }
}
