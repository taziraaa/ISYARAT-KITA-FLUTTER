import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class SegmentedTabs extends StatelessWidget {
  final List<String> labels;
  final List<int?> counts;
  final int index;
  final ValueChanged<int> onChanged;
  const SegmentedTabs({
    super.key,
    required this.labels,
    required this.counts,
    required this.index,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AdminColors.tint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            for (var k = 0; k < labels.length; k++) Expanded(child: _seg(k)),
          ],
        ),
      );

  Widget _seg(int k) {
    final active = k == index;
    final n = counts[k];
    return Semantics(
      button: true,
      selected: active,
      label: n == null ? labels[k] : '${labels[k]} $n',
      excludeSemantics: true,
      onTap: () => onChanged(k),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(k),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? AdminColors.border : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                labels[k],
                style: AppText.base(
                  size: 14,
                  weight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? AdminColors.primary : AdminColors.inkMuted,
                ),
              ),
              if (n != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: active ? AdminColors.tint : Colors.white54,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$n',
                    style: AppText.base(
                      size: 12,
                      weight: FontWeight.w700,
                      color: active
                          ? AdminColors.primaryDark
                          : AdminColors.inkMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
