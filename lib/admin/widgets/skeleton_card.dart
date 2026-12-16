import 'package:material_ui/material_ui.dart';

import '../admin_theme.dart';

class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key});
  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    Widget bar(double w) => FractionallySizedBox(
          widthFactor: w,
          child: Container(
            height: 14,
            decoration: BoxDecoration(
              color: AdminColors.tint,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
        );
    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AdminColors.tint,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [bar(.7), const SizedBox(height: 10), bar(.4)],
            ),
          ),
        ],
      ),
    );
    if (still) return card;
    return AnimatedBuilder(
      animation: _a,
      builder: (_, child) =>
          Opacity(opacity: 0.5 + 0.5 * _a.value, child: child),
      child: card,
    );
  }
}
