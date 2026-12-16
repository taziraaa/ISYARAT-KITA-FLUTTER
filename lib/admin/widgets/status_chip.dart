import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color bg;
  final Color fg;
  const StatusChip._(this.label, this.icon, this.bg, this.fg);

  const StatusChip.published({Key? key})
      : this._('Terbit', Icons.check_circle_outline, AdminColors.safeBg,
            AdminColors.safeText);
  const StatusChip.draft({Key? key})
      : this._('Draft', Icons.edit_outlined, AdminColors.warnBg,
            AdminColors.warnText);
  const StatusChip.unsaved({Key? key})
      : this._('Belum disimpan', Icons.circle, AdminColors.warnBg,
            AdminColors.warnText);

  @override
  Widget build(BuildContext context) => Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Icon(icon, size: icon == Icons.circle ? 8 : 14, color: fg),
            const SizedBox(width: 6),
            Text(label,
                style:
                    AppText.base(size: 12, weight: FontWeight.w700, color: fg)),
          ],
        ),
      );
}
