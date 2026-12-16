import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../admin_theme.dart';

class PillSwitch extends StatefulWidget {
  final bool value;

  /// Callback harus menangani galatnya sendiri (tampilkan toast). Jika
  /// melempar galat, toggle tetap kembali ke [value] semula.
  final Future<void> Function(bool next) onChanged;
  final String semanticLabel;
  const PillSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  @override
  State<PillSwitch> createState() => _PillSwitchState();
}

class _PillSwitchState extends State<PillSwitch> {
  bool? _pending; // nilai sementara selama menunggu

  Future<void> _tap() async {
    if (_pending != null) return;
    HapticFeedback.selectionClick();
    setState(() => _pending = !widget.value);
    try {
      await widget.onChanged(!widget.value);
    } catch (_) {
      // posisi kembali otomatis karena widget.value tidak berubah
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final on = _pending ?? widget.value;
    return Semantics(
      toggled: widget.value,
      label: widget.semanticLabel,
      onTap: _tap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: SizedBox(
          width: 52,
          height: 48, // target sentuh 48 dp
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              width: 52,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: on ? AdminColors.primary : AdminColors.track,
                borderRadius: BorderRadius.circular(15),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: _pending == null
                      ? null
                      : const Padding(
                          padding: EdgeInsets.all(5),
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AdminColors.primary),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
