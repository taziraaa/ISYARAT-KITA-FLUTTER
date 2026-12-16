import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Durasi standar animasi USER (200-400 ms).
const Duration kUserFast = Duration(milliseconds: 200);
const Duration kUserBase = Duration(milliseconds: 280);
const Duration kUserSlow = Duration(milliseconds: 340);

/// True jika pengguna meminta pengurangan animasi (reduced motion).
bool userReduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Durasi yang menghormati pengaturan reduced motion.
Duration userDuration(BuildContext context, [Duration d = kUserBase]) =>
    userReduceMotion(context) ? Duration.zero : d;

/// Animasi masuk "pop-up": membesar dari kecil + fade in + naik sedikit,
/// dengan efek memantul halus di akhir. Dipakai sekali saat widget pertama
/// kali muncul. [index] mengatur jeda bertingkat (staggered).
class UserReveal extends StatefulWidget {
  const UserReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offset = 24,
  });

  final Widget child;

  /// Urutan elemen. Setiap urutan menambah jeda 70 ms (maksimal 6 langkah).
  final int index;

  /// Jarak geser vertikal awal dalam piksel.
  final double offset;

  @override
  State<UserReveal> createState() => _UserRevealState();
}

class _UserRevealState extends State<UserReveal>
    with SingleTickerProviderStateMixin {
  static const int _staggerMs = 70;
  static const int _durationMs = 380;

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _pop;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final delayMs = math.min(widget.index, 6) * _staggerMs;
    final totalMs = _durationMs + delayMs;
    final begin = delayMs / totalMs;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, 1.0, curve: Curves.easeOut),
    );
    _pop = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, 1.0, curve: Curves.easeOutBack),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (userReduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _fade,
        child: AnimatedBuilder(
          animation: _pop,
          builder: (context, child) {
            final t = _pop.value;
            return Transform.translate(
              offset: Offset(0, widget.offset * (1 - t)),
              child: Transform.scale(
                scale: 0.9 + 0.1 * t,
                child: child,
              ),
            );
          },
          child: widget.child,
        ),
      );
}

/// Transisi antarhalaman USER: pop-up (scale + fade) yang konsisten.
Route<T> userRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (userReduceMotion(context)) return child;
        final fade = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
          reverseCurve: Curves.easeIn,
        );
        final pop = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: fade,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1).animate(pop),
            child: child,
          ),
        );
      },
    );
