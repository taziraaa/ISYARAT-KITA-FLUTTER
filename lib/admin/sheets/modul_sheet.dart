import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/admin/admin_modul_view_model.dart';
import '../../viewmodels/error_messages.dart';
import '../../theme.dart';
import '../admin_theme.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_field.dart';
import '../widgets/admin_sheet.dart';
import '../widgets/illustration_picker.dart';
import '../widgets/inline_banner.dart';

Future<String?> showModulSheet(
  BuildContext context, {
  String? id,
  String title = '',
  String description = '',
  String? coverAsset,
  bool published = false,
  int materi = 0,
  int soal = 0,
}) =>
    showAdminSheet<String>(
      context,
      (_) => _ModulSheet(
        id: id,
        title: title,
        description: description,
        coverAsset: coverAsset,
        published: published,
        materi: materi,
        soal: soal,
      ),
    );

class _ModulSheet extends StatefulWidget {
  final String? id;
  final String title;
  final String description;
  final String? coverAsset;
  final bool published;
  final int materi;
  final int soal;
  const _ModulSheet({
    required this.id,
    required this.title,
    required this.description,
    required this.coverAsset,
    required this.published,
    required this.materi,
    required this.soal,
  });

  @override
  State<_ModulSheet> createState() => _ModulSheetState();
}

class _ModulSheetState extends State<_ModulSheet> {
  late String _title = widget.title;
  late String _desc = widget.description;
  late String? _cover = widget.coverAsset;
  String? _titleError;
  String? _descError;
  String? _formError;
  bool _saving = false;

  bool get _edit => widget.id != null;

  Future<void> _save() async {
    final title = _title.trim();
    String? te;
    String? de;
    if (title.isEmpty) te = 'Judul modul wajib diisi.';
    if (title.length > 100) te = 'Judul maksimal 100 karakter.';
    if (_desc.trim().length > 1000) de = 'Deskripsi maksimal 1000 karakter.';
    if (te != null || de != null) {
      setState(() {
        _titleError = te;
        _descError = de;
      });
      return;
    }
    setState(() {
      _saving = true;
      _formError = null;
    });
    final svc = context.read<AdminModulViewModel>();
    try {
      if (_edit) {
        await svc.ubah(
          id: widget.id!,
          title: title,
          description: _desc,
          coverAsset: _cover ?? '',
        );
      } else {
        await svc.tambah(
          title: title,
          description: _desc,
          coverAsset: _cover,
        );
      }
      if (!mounted) return;
      Navigator.pop(
        context,
        _edit
            ? 'Judul dan deskripsi modul diperbarui.'
            : 'Modul ditambahkan sebagai draft. Isi materi dan kuis lewat '
                'menu ⋮, lalu terbitkan.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _formError = 'Gagal menyimpan: ${pesanError(e)}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _title.trim().isEmpty ? 'Judul modul' : _title.trim();
    return PopScope(
      canPop: !_saving,
      child: AdminSheet(
        title: _edit ? 'Edit modul' : 'Modul baru',
        children: [
          AdminField(
            key: const ValueKey('judul'),
            label: 'Judul modul',
            initial: widget.title,
            hint: 'Mis. Etika berkomunikasi',
            maxLength: 100,
            errorText: _titleError,
            onChanged: (v) => setState(() {
              _title = v;
              _titleError = null;
            }),
          ),
          const SizedBox(height: 16),
          AdminField(
            key: const ValueKey('deskripsi'),
            label: 'Deskripsi (opsional)',
            initial: widget.description,
            hint: 'Ringkasan isi modul',
            maxLines: 3,
            maxLength: 1000,
            errorText: _descError,
            onChanged: (v) => setState(() {
              _desc = v;
              _descError = null;
            }),
          ),
          const SizedBox(height: 20),
          IllustrationPicker(
            value: _cover,
            onChanged: (v) => setState(() => _cover = v),
          ),
          const SizedBox(height: 20),
          Text('PRATINJAU KARTU MODUL', style: AdminText.eyebrow()),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AdminColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AdminColors.tint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: illustrationIcon(_cover, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AdminText.cardTitle()),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.published ? 'Terbit' : 'Draft'} · '
                        '${widget.materi} materi · ${widget.soal} soal',
                        style: AdminText.caption(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          InlineBanner(
            kind: BannerKind.info,
            message: _edit
                ? 'Perubahan judul dan deskripsi langsung terlihat oleh user '
                    'bila modul sudah terbit.'
                : 'Modul baru dibuat sebagai draft. Isi materi dan kuis, '
                    'lalu terbitkan.',
          ),
          if (_formError != null) ...[
            const SizedBox(height: 12),
            InlineBanner(kind: BannerKind.error, message: _formError),
          ],
          const SizedBox(height: 20),
          AdminButton(
            _saving
                ? 'Menyimpan…'
                : (_edit ? 'Simpan perubahan' : 'Simpan modul'),
            loading: _saving,
            onPressed: _save,
          ),
          const SizedBox(height: 4),
          Center(
            child: TextButton(
              onPressed: _saving ? null : () => Navigator.pop(context),
              child: Text('Batal', style: AppText.link(size: 15)),
            ),
          ),
        ],
      ),
    );
  }
}
