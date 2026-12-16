import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class AnimatedCount extends StatelessWidget {
  final int? value; // null = belum siap
  final TextStyle style;
  const AnimatedCount({super.key, required this.value, required this.style});

  @override
  Widget build(BuildContext context) {
    if (value == null) return Text('—', style: style);
    final still = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value!.toDouble()),
      duration: still ? Duration.zero : const Duration(milliseconds: 300),
      builder: (_, v, __) => Text('${v.round()}', style: style),
    );
  }
}

enum StatVariant { normal, warn, ok }

class StatCard extends StatelessWidget {
  final IconData icon;
  final int? value;
  final String label;
  final VoidCallback onTap;
  final StatVariant variant;
  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
    this.variant = StatVariant.normal,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color tile, Color fg, Color sub) =
        switch (variant) {
      StatVariant.normal => (
          Colors.white,
          AdminColors.border,
          AdminColors.tint,
          AdminColors.ink,
          AdminColors.inkMuted
        ),
      StatVariant.warn => (
          AdminColors.warnBg,
          AdminColors.warn,
          const Color(0x33F2B01E),
          AdminColors.warnText,
          AdminColors.warnText
        ),
      StatVariant.ok => (
          AdminColors.safeBg,
          AdminColors.safe,
          const Color(0x332FB36B),
          AdminColors.safeText,
          AdminColors.safeText
        ),
    };
    final iconColor = variant == StatVariant.normal ? AdminColors.primary : fg;
    final valueText = variant == StatVariant.ok ? 'Aman' : '${value ?? '—'}';
    return Semantics(
      button: true,
      label: '$label: $valueText',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: bg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tile,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 20, color: iconColor),
                ),
                const SizedBox(height: 12),
                if (variant == StatVariant.ok)
                  Text('Aman', style: AdminText.stat().copyWith(color: fg))
                else
                  AnimatedCount(
                    value: value,
                    style: AdminText.stat().copyWith(color: fg),
                  ),
                const SizedBox(height: 2),
                Text(label, style: AppText.base(size: 13, color: sub)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
