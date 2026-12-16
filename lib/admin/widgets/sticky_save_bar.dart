import 'package:material_ui/material_ui.dart';

import '../admin_theme.dart';
import 'admin_button.dart';

class StickySaveBar extends StatelessWidget {
  final String label;
  final bool saving;
  final VoidCallback? onPressed;
  const StickySaveBar({
    super.key,
    required this.label,
    required this.saving,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AdminColors.border)),
          boxShadow: [
            BoxShadow(
              color: Color(0x14167C87),
              blurRadius: 12,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: AdminButton(
              saving ? 'Menyimpan…' : label,
              icon: saving ? null : Icons.save_outlined,
              loading: saving,
              onPressed: onPressed,
            ),
          ),
        ),
      );
}
