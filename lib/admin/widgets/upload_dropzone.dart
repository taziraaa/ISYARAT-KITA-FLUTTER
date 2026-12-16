import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';
import 'dashed_box.dart';

class UploadDropzone extends StatelessWidget {
  final String title;
  final String caption;
  final VoidCallback? onTap;
  final bool compact;
  final Uint8List? preview;
  final bool hasError;
  const UploadDropzone({
    super.key,
    required this.title,
    required this.caption,
    required this.onTap,
    this.compact = false,
    this.preview,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    if (preview != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Image.memory(preview!,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                cacheWidth: 800),
            Positioned(
              right: 12,
              bottom: 12,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Text('Ganti',
                        style: AppText.base(
                            size: 14,
                            weight: FontWeight.w700,
                            color: AdminColors.primary)),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    final content = compact
        ? SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.add_photo_alternate_outlined,
                      color: AdminColors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: AppText.base(
                                size: 14,
                                weight: FontWeight.w700,
                                color: AdminColors.primary)),
                        Text(caption,
                            style: AppText.base(
                                size: 12, color: AdminColors.inkMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AdminColors.tint,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.upload, color: AdminColors.primary),
                ),
                const SizedBox(height: 8),
                Text(title,
                    style: AppText.base(
                        size: 15,
                        weight: FontWeight.w700,
                        color: AdminColors.primary)),
                const SizedBox(height: 2),
                Text(caption,
                    style: AppText.base(size: 12, color: AdminColors.inkMuted)),
              ],
            ),
          );
    return Semantics(
      button: true,
      label: '$title. $caption',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DashedBox(
          color: hasError ? AdminColors.danger : AdminColors.tintBorder,
          radius: 20,
          fill: const Color(0x80E6F3F2), // tint 50%
          child: SizedBox(width: double.infinity, child: content),
        ),
      ),
    );
  }
}
