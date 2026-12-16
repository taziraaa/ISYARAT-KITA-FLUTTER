import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class AdminNavItem {
  final IconData icon;
  final String label;
  const AdminNavItem(this.icon, this.label);
}

class AdminNavBar extends StatelessWidget {
  final int index;
  final List<AdminNavItem> items;
  final ValueChanged<int> onChanged;
  const AdminNavBar({
    super.key,
    required this.index,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Container(
            height: 56,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AdminColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14167C87),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var k = 0; k < items.length; k++) _item(k),
              ],
            ),
          ),
        ),
      );

  Widget _item(int k) {
    final active = k == index;
    return Expanded(
      flex: active ? 3 : 2,
      child: Semantics(
        button: true,
        selected: active,
        label: items[k].label,
        excludeSemantics: true,
        onTap: () => onChanged(k),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(k),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? AdminColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  items[k].icon,
                  size: 22,
                  color: active ? Colors.white : AdminColors.inkMuted,
                ),
                if (active) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      items[k].label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.base(
                        size: 12,
                        weight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}