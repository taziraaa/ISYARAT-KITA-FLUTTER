import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class AdminBackHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final Widget? trailing;
  const AdminBackHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Kembali',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: AdminColors.border),
                fixedSize: const Size(48, 48),
              ),
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back, color: AdminColors.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.base(size: 20, weight: FontWeight.w600)),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}
