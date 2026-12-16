import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../models/kamus_entry.dart';
import '../admin_theme.dart';

class AssetThumb extends StatelessWidget {
  final KamusEntry asset;
  final int? cacheWidth;
  const AssetThumb({super.key, required this.asset, this.cacheWidth});

  @override
  Widget build(BuildContext context) {
    Widget icon(IconData i, {double size = 32}) =>
        Center(child: Icon(i, color: AdminColors.primary, size: size));
    Widget child;
    if (asset.bytes != null) {
      child = Image.memory(asset.bytes!,
          fit: BoxFit.cover, cacheWidth: cacheWidth, gaplessPlayback: true);
    } else if (asset.isVideo) {
      child = icon(Icons.play_circle_outline, size: 44);
    } else if (asset.path != null) {
      child = Image.asset(asset.path!,
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          errorBuilder: (_, __, ___) => icon(Icons.broken_image_outlined));
    } else {
      child = icon(Icons.image_outlined);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        color: AdminColors.tint,
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            if (asset.isVideo)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('Video',
                      style: AppText.base(
                          size: 11,
                          weight: FontWeight.w700,
                          color: AdminColors.primaryDark)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AssetCard extends StatelessWidget {
  final KamusEntry asset;
  final int cacheWidth;
  final VoidCallback? onOpen; // hanya untuk video
  final VoidCallback onEdit;
  final VoidCallback? onRemove; // null = tidak ada aksi hapus/kembalikan
  const AssetCard({
    super.key,
    required this.asset,
    required this.cacheWidth,
    required this.onEdit,
    this.onOpen,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final kind = asset.isLetter ? 'Huruf' : 'Kata';
    final media = asset.isVideo ? 'Video' : 'Gambar';
    return Semantics(
      container: true,
      label: '$kind ${asset.key}, ${media.toLowerCase()}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0F167C87), blurRadius: 16, offset: Offset(0, 4)),
          ],
        ),
        child: Material(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AdminColors.border),
          ),
          child: InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: AssetThumb(asset: asset, cacheWidth: cacheWidth),
                  ),
                  const SizedBox(height: 8),
                  Text(asset.key,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.base(size: 18, weight: FontWeight.w700)),
                  Text('$kind · $media',
                      style:
                          AppText.base(size: 12, color: AdminColors.inkMuted)),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        tooltip: 'Edit asset ${asset.key}',
                        constraints:
                            const BoxConstraints(minWidth: 48, minHeight: 48),
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined,
                            color: AdminColors.primary),
                      ),
                      if (onRemove != null)
                        IconButton(
                          tooltip: asset.isLetter
                              ? 'Kembalikan huruf ${asset.key}'
                              : 'Hapus kata ${asset.key}',
                          constraints:
                              const BoxConstraints(minWidth: 48, minHeight: 48),
                          onPressed: onRemove,
                          icon: Icon(
                            asset.isLetter
                                ? Icons.restore
                                : Icons.delete_outline,
                            color: asset.isLetter
                                ? AdminColors.primary
                                : AdminColors.danger,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
