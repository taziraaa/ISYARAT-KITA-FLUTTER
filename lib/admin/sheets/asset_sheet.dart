import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/error_messages.dart';
import '../../viewmodels/kamus_view_model.dart';
import '../../theme.dart';
import '../../models/kamus_entry.dart';
import '../admin_theme.dart';
import '../image_picking.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_field.dart';
import '../widgets/admin_sheet.dart';
import '../widgets/asset_card.dart';
import '../widgets/inline_banner.dart';
import '../widgets/upload_dropzone.dart';

Future<String?> showAssetSheet(BuildContext context, {KamusEntry? edit}) =>
    showAdminSheet<String>(context, (_) => _AssetSheet(edit: edit));

class _AssetSheet extends StatefulWidget {
  final KamusEntry? edit;
  const _AssetSheet({required this.edit});

  @override
  State<_AssetSheet> createState() => _AssetSheetState();
}

class _AssetSheetState extends State<_AssetSheet> {
  late String _key = widget.edit?.key ?? '';
  late Uint8List? _bytes = widget.edit?.bytes;
  String? _nameError;
  String? _imageError;
  String? _formError;
  bool _saving = false;

  bool get _lockName => widget.edit?.isLetter == true;

  Future<void> _pick() async {
    final (bytes, err) = await pickModuleImage();
    if (!mounted) return;
    if (err != null) {
      setState(() => _imageError = err);
      return;
    }
    if (bytes != null) {
      setState(() {
        _bytes = bytes;
        _imageError = null;
      });
    }
  }

  Future<void> _save() async {
    final edit = widget.edit;
    var nama = _key.trim();
    if (edit != null && edit.isLetter && nama.toUpperCase() == edit.key) {
      nama = edit.key;
    }
    final kembar = context.read<KamusViewModel>().assets.any(
          (a) =>
              a.key != edit?.key && a.key.toLowerCase() == nama.toLowerCase(),
        );

    String? ne;
    if (nama.isEmpty) {
      ne = 'Nama wajib diisi.';
    } else if (!RegExp(r'^[A-Za-z][A-Za-z0-9 -]{0,39}$').hasMatch(nama)) {
      ne = 'Awali dengan huruf, maksimal 40 karakter.';
    } else if (edit?.isLetter == true && nama != edit!.key) {
      ne = 'Nama huruf tidak bisa diubah.';
    } else if (kembar) {
      ne = 'Asset “$nama” sudah ada.';
    } else if (edit?.isLetter != true && nama.length < 2) {
      ne = 'Kata minimal 2 karakter.';
    }
    final ie = _bytes == null ? 'Gambar belum dipilih.' : null;

    if (ne != null || ie != null) {
      setState(() {
        _nameError = ne;
        _imageError = ie;
      });
      return;
    }

    setState(() {
      _saving = true;
      _formError = null;
    });
    try {
      await context
          .read<KamusViewModel>()
          .simpan(nama, _bytes!, keyLama: edit?.key);
      if (!mounted) return;
      Navigator.pop(context, 'Asset “$nama” disimpan.');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _formError = e is FormatException
            ? e.message
            : 'Gagal menyimpan: ${pesanError(e)}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.edit;
    return PopScope(
      canPop: !_saving,
      child: AdminSheet(
        title: edit == null ? 'Asset baru' : 'Edit asset',
        children: [
          AdminField(
            key: const ValueKey('nama-asset'),
            label: 'Huruf atau kata',
            initial: _key,
            hint: 'Contoh: A atau Apel',
            helper: _lockName
                ? 'Nama huruf tidak bisa diubah.'
                : 'Contoh: A atau Apel. Kata minimal 2 karakter.',
            enabled: !_lockName,
            lockedIcon: _lockName ? Icons.lock_outline : null,
            errorText: _nameError,
            onChanged: (v) => setState(() {
              _key = v;
              _nameError = null;
            }),
          ),
          const SizedBox(height: 20),
          Text('GAMBAR ISYARAT', style: AdminText.eyebrow()),
          const SizedBox(height: 8),
          if (edit != null && _bytes == null) ...[
            Row(
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: AssetThumb(asset: edit, cacheWidth: 200),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Gambar saat ini. Pilih gambar baru untuk menggantinya.',
                    style: AdminText.caption(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          UploadDropzone(
            title: 'Pilih gambar dari galeri',
            caption: 'PNG, JPG, atau WebP, maksimal 300 KB',
            preview: _bytes,
            hasError: _imageError != null,
            onTap: _pick,
          ),
          if (_imageError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline,
                      size: 16, color: AdminColors.dangerStrong),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(_imageError!,
                        style: AppText.base(
                            size: 13, color: AdminColors.dangerStrong)),
                  ),
                ],
              ),
            ),
          if (_formError != null) ...[
            const SizedBox(height: 12),
            InlineBanner(kind: BannerKind.error, message: _formError),
          ],
          const SizedBox(height: 20),
          AdminButton(
            _saving
                ? 'Menyimpan…'
                : (edit == null ? 'Simpan asset' : 'Simpan perubahan'),
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
