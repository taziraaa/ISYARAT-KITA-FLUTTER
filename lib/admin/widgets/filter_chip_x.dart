import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class FilterChipX extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;
  const FilterChipX({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final text = count == null ? label : '$label $count';
    return Semantics(
      button: true,
      selected: selected,
      label: text,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AdminColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected ? AdminColors.primary : AdminColors.border,
                ),
              ),
              child: Text(
                text,
                style: AppText.base(
                  size: 14,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? Colors.white : AdminColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
