import 'package:material_ui/material_ui.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../asset_video_player.dart';
import '../../theme.dart';
import '../../models/modul_draft.dart';
import '../admin_theme.dart';
import '../sheets/media_picker_sheet.dart';
import 'admin_button.dart';
import 'admin_field.dart';
import 'upload_dropzone.dart';

class MateriAccordion extends StatelessWidget {
  final int number;
  final MateriDraft materi;
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onChanged; // dipanggil setelah model berubah
  final VoidCallback onPickMedia;
  final VoidCallback onAddImage;
  final ValueChanged<int> onRemoveImage;
  const MateriAccordion({
    super.key,
    required this.number,
    required this.materi,
    required this.expanded,
    required this.onToggle,
    required this.onDelete,
    required this.onChanged,
    required this.onPickMedia,
    required this.onAddImage,
    required this.onRemoveImage,
  });

  static String? _ytError(String? v) {
    final url = (v ?? '').trim();
    if (url.isEmpty) return null;
    return YoutubePlayerController.convertUrlToId(url) == null
        ? 'Link YouTube tidak valid.'
        : null;
  }

  @override
  Widget build(BuildContext context) =>
      expanded ? _expanded(context) : _collapsed();

  Widget _collapsed() => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AdminColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                          text: 'MATERI $number',
                          style:
                              AdminText.eyebrow(color: AdminColors.primaryDark),
                        ),
                        if (materi.title.trim().isNotEmpty)
                          TextSpan(
                            text: '  ·  ${materi.title.trim()}',
                            style:
                                AppText.base(size: 14, weight: FontWeight.w600),
                          ),
                      ]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.expand_more, color: AdminColors.inkMuted),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _expanded(BuildContext context) {
    final path = materi.assetPath;
    final hasMedia = path != null && path.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminColors.primary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('MATERI $number',
                    style: AdminText.eyebrow(color: AdminColors.primaryDark)),
              ),
              IconButton(
                tooltip: 'Hapus materi $number',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onDelete,
                icon:
                    const Icon(Icons.delete_outline, color: AdminColors.danger),
              ),
              IconButton(
                tooltip: 'Tutup materi $number',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onToggle,
                icon: const Icon(Icons.expand_less, color: AdminColors.ink),
              ),
            ],
          ),
          AdminField(
            label: 'Judul materi',
            initial: materi.title,
            hint: 'Contoh: Cara menyapa dengan sopan',
            maxLength: 200,
            errorText: materi.title.length > 200
                ? 'Judul materi maksimal 200 karakter.'
                : null,
            onChanged: (v) {
              materi.title = v;
              onChanged();
            },
          ),
          const SizedBox(height: 16),
          AdminField(
            label: 'Isi materi',
            initial: materi.body,
            maxLines: 5,
            maxLength: 10000,
            errorText: materi.body.length > 10000
                ? 'Isi materi maksimal 10.000 karakter.'
                : null,
            onChanged: (v) {
              materi.body = v;
              onChanged();
            },
          ),
          const SizedBox(height: 16),
          Text('MEDIA', style: AdminText.eyebrow()),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AdminColors.field,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminColors.border),
            ),
            child: Row(
              children: [
                mediaThumb(path),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hasMedia ? mediaLabel(path)! : 'Tanpa media',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppText.base(size: 15, weight: FontWeight.w600)),
                      Text(
                        !hasMedia
                            ? 'Belum dipilih'
                            : (isVideoPath(path)
                                ? 'Video bawaan'
                                : 'Ilustrasi bawaan'),
                        style: AdminText.caption(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AdminButton('Ganti',
                    compact: true, outline: true, onPressed: onPickMedia),
              ],
            ),
          ),
          if (hasMedia) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: isVideoPath(path)
                  ? AssetVideoPlayer(assetPath: path)
                  : Image.asset(
                      path,
                      height: 130,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
            ),
          ],
          const SizedBox(height: 16),
          AdminField(
            label: 'Link YouTube (opsional)',
            initial: materi.youtubeUrl ?? '',
            hint: 'https://youtu.be/...',
            errorText: _ytError(materi.youtubeUrl),
            onChanged: (v) {
              materi.youtubeUrl = v;
              onChanged();
            },
          ),
          const SizedBox(height: 16),
          Text('GAMBAR MATERI', style: AdminText.eyebrow()),
          const SizedBox(height: 8),
          for (var k = 0; k < materi.images.length; k++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.memory(materi.images[k],
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        cacheWidth: 300,
                        gaplessPlayback: true),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Hapus gambar ${k + 1}',
                    constraints:
                        const BoxConstraints(minWidth: 48, minHeight: 48),
                    onPressed: () => onRemoveImage(k),
                    icon: const Icon(Icons.delete_outline,
                        color: AdminColors.danger),
                  ),
                ],
              ),
            ),
          if (materi.images.length < 2)
            UploadDropzone(
              compact: true,
              title: 'Tambah gambar materi (${materi.images.length}/2)',
              caption: 'PNG, JPG, atau WebP, maksimal 300 KB',
              onTap: onAddImage,
            )
          else
            Text('Maksimal 2 gambar', style: AdminText.caption()),
        ],
      ),
    );
  }
}
