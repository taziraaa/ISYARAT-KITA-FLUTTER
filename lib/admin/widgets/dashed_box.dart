import 'package:material_ui/material_ui.dart';

class DashedBox extends StatelessWidget {
  final Widget child;
  final Color color;
  final double radius;
  final Color? fill;
  const DashedBox({
    super.key,
    required this.child,
    required this.color,
    this.radius = 16,
    this.fill,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _DashPainter(color, radius, fill),
        child: child,
      );
}

class _DashPainter extends CustomPainter {
  final Color color;
  final double radius;
  final Color? fill;
  _DashPainter(this.color, this.radius, this.fill);

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    if (fill != null) canvas.drawRRect(rrect, Paint()..color = fill!);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(rrect);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter o) =>
      o.color != color || o.radius != radius || o.fill != fill;
}
