import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class AdminField extends StatefulWidget {
  final String label; // boleh kosong = tanpa judul kecil
  final String initial;
  final ValueChanged<String> onChanged;
  final String hint;
  final String? helper;
  final int maxLines;
  final int? maxLength; // hanya untuk penghitung, bukan pemotong
  final String? errorText;
  final bool invalid; // gaya galat tanpa pesan
  final bool highlight; // gaya "jawaban benar"
  final String? Function(String?)? validator;
  final bool enabled;
  final IconData? lockedIcon; // mis. Icons.lock_outline untuk huruf asset

  const AdminField({
    super.key,
    required this.label,
    required this.initial,
    required this.onChanged,
    this.hint = '',
    this.helper,
    this.maxLines = 1,
    this.maxLength,
    this.errorText,
    this.invalid = false,
    this.highlight = false,
    this.validator,
    this.enabled = true,
    this.lockedIcon,
  });

  @override
  State<AdminField> createState() => _AdminFieldState();
}

class _AdminFieldState extends State<AdminField> {
  late final TextEditingController _c =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null || widget.invalid;
    OutlineInputBorder b(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: 1.5),
        );
    final normalBorder =
        widget.highlight ? AdminColors.primary : AdminColors.border;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(widget.label.toUpperCase(), style: AdminText.eyebrow()),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: _c,
          enabled: widget.enabled,
          maxLines: widget.maxLines,
          validator: widget.validator,
          autovalidateMode: widget.validator == null
              ? null
              : AutovalidateMode.onUserInteraction,
          onChanged: (v) {
            widget.onChanged(v);
            setState(() {}); // untuk penghitung karakter
          },
          style: AppText.base(
            color: widget.enabled ? AdminColors.ink : AdminColors.inkMuted,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppText.base(color: AdminColors.inkMuted),
            filled: true,
            fillColor: hasError
                ? AdminColors.dangerBg
                : (widget.highlight ? AdminColors.tint : AdminColors.field),
            suffixIcon: widget.lockedIcon == null
                ? null
                : Icon(widget.lockedIcon, color: AdminColors.inkMuted),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: b(hasError ? AdminColors.danger : normalBorder),
            focusedBorder: b(AdminColors.primary),
            disabledBorder: b(AdminColors.border),
            errorBorder: b(AdminColors.danger),
            focusedErrorBorder: b(AdminColors.danger),
            border: b(AdminColors.border),
          ),
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline,
                    size: 16, color: AdminColors.dangerStrong),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.errorText!,
                    style:
                        AppText.base(size: 13, color: AdminColors.dangerStrong),
                  ),
                ),
              ],
            ),
          ),
        if (widget.helper != null || widget.maxLength != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(widget.helper ?? '',
                      style:
                          AppText.base(size: 12, color: AdminColors.inkMuted)),
                ),
                if (widget.maxLength != null)
                  Text(
                    '${_c.text.length}/${widget.maxLength}',
                    style: AppText.base(
                      size: 12,
                      color: _c.text.length > widget.maxLength!
                          ? AdminColors.dangerStrong
                          : AdminColors.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
