import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../models/modul_draft.dart';
import '../admin_theme.dart';
import '../image_picking.dart';
import '../validators.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_field.dart';
import '../widgets/admin_sheet.dart';
import '../widgets/inline_banner.dart';
import '../widgets/upload_dropzone.dart';

Future<SoalDraft?> showSoalSheet(BuildContext context, {SoalDraft? edit}) =>
    showAdminSheet<SoalDraft>(context, (_) => _SoalSheet(edit: edit));

class _SoalSheet extends StatefulWidget {
  final SoalDraft? edit;
  const _SoalSheet({required this.edit});

  @override
  State<_SoalSheet> createState() => _SoalSheetState();
}

class _SoalSheetState extends State<_SoalSheet> {
  late final SoalDraft _q = widget.edit?.copy() ??
      SoalDraft('', [OptionDraft(), OptionDraft(), OptionDraft(), OptionDraft()]);

  String? _error;
  Set<int> _bad = {}; // -1 = pertanyaan, 0..3 = pilihan

  /// Galat hilang saat admin mengetik lagi.
  void _touch() {
    if (_error != null || _bad.isNotEmpty) {
      setState(() {
        _error = null;
        _bad = {};
      });
    }
  }

  Set<int> _badFields() => {
        if (_q.text.trim().isEmpty || _q.text.length > 1000) -1,
        for (var i = 0; i < _q.options.length; i++)
          if (_q.options[i].text.trim().isEmpty ||
              _q.options[i].text.length > 500)
            i,
      };

  void _submit() {
    final msg = validasiSoal(_q);
    if (msg != null) {
      setState(() {
        _error = msg;
        _bad = _badFields();
      });
      return;
    }
    Navigator.pop(context, _q);
  }

  Future<void> _pick() async {
    final (bytes, err) = await pickModuleImage();
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    if (bytes != null) setState(() => _q.image = bytes);
  }

  @override
  Widget build(BuildContext context) => AdminSheet(
        title: widget.edit == null ? 'Tambah soal' : 'Edit soal',
        children: [
          AdminField(
            key: const ValueKey('pertanyaan'),
            label: 'Pertanyaan',
            initial: _q.text,
            hint: 'Tulis pertanyaan',
            maxLines: 2,
            maxLength: 1000,
            invalid: _bad.contains(-1),
            onChanged: (v) {
              _q.text = v;
              _touch();
            },
          ),
          const SizedBox(height: 16),
          if (_q.image == null)
            UploadDropzone(
              compact: true,
              title: 'Pilih gambar soal',
              caption: 'Opsional · maksimal 300 KB',
              onTap: _pick,
            )
          else
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(_q.image!,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                      cacheWidth: 300,
                      gaplessPlayback: true),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AdminButton('Ganti',
                          compact: true, outline: true, onPressed: _pick),
                      const SizedBox(height: 4),
                      TextButton(
                        style: TextButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          minimumSize: const Size(48, 48),
                        ),
                        onPressed: () => setState(() => _q.image = null),
                        child: Text('Hapus gambar soal',
                            style: AppText.base(
                                size: 14,
                                weight: FontWeight.w700,
                                color: AdminColors.dangerStrong)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 6),
          Text('Pilihan jawaban hanya berupa teks.',
              style: AppText.base(size: 12, color: AdminColors.inkMuted)),
          const SizedBox(height: 20),
          Text('PILIHAN JAWABAN', style: AdminText.eyebrow()),
          const SizedBox(height: 4),
          Text('Ketuk lingkaran untuk menandai jawaban benar.',
              style: AdminText.caption()),
          const SizedBox(height: 8),
          for (var i = 0; i < _q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  _radio(i),
                  const SizedBox(width: 4),
                  Expanded(
                    child: AdminField(
                      key: ValueKey('opsi$i'),
                      label: '',
                      initial: _q.options[i].text,
                      hint: 'Jawaban ${String.fromCharCode(65 + i)}',
                      highlight: _q.correct == i,
                      invalid: _bad.contains(i),
                      onChanged: (v) {
                        _q.options[i].text = v;
                        _touch();
                      },
                    ),
                  ),
                ],
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 4),
            InlineBanner(kind: BannerKind.error, message: _error),
          ],
          const SizedBox(height: 16),
          AdminButton('Simpan soal', onPressed: _submit),
        ],
      );

  Widget _radio(int i) {
    final on = _q.correct == i;
    final letter = String.fromCharCode(65 + i);
    return Semantics(
      button: true,
      selected: on,
      label:
          'Jawaban $letter, ${on ? 'benar, dipilih' : 'tandai sebagai benar'}',
      excludeSemantics: true,
      onTap: () => setState(() => _q.correct = i),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _q.correct = i),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: on ? AdminColors.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: on ? AdminColors.primary : AdminColors.inkMuted,
                  width: 2,
                ),
              ),
              child: on
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
