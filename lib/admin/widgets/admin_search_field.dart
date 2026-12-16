import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';

class AdminSearchField extends StatefulWidget {
  final String hint;
  final String initial;
  final ValueChanged<String> onChanged;
  const AdminSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.initial = '',
  });

  @override
  State<AdminSearchField> createState() => _AdminSearchFieldState();
}

class _AdminSearchFieldState extends State<AdminSearchField> {
  late final _c = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: 1.5),
        );
    return TextField(
      controller: _c,
      onChanged: (v) {
        widget.onChanged(v);
        setState(() {});
      },
      style: AppText.base(color: AdminColors.ink),
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AppText.base(color: AdminColors.inkMuted),
        prefixIcon: const Icon(Icons.search, color: AdminColors.inkMuted),
        suffixIcon: _c.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Hapus pencarian',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: const Icon(Icons.close, color: AdminColors.inkMuted),
                onPressed: () {
                  _c.clear();
                  widget.onChanged('');
                  setState(() {});
                },
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        enabledBorder: b(AdminColors.border),
        focusedBorder: b(AdminColors.primary),
        border: b(AdminColors.border),
      ),
    );
  }
}
