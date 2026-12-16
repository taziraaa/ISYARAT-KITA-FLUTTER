import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';
import '../widgets/admin_sheet.dart';

const kModuleArt = <String, String>{
  'assets/modules/modul_01_abjad.png': 'Abjad dan ejaan jari',
  'assets/modules/modul_02_sapaan.png': 'Sapaan dan kosakata',
  'assets/modules/modul_03_angka_waktu.png': 'Angka dan waktu',
  'assets/modules/modul_04_keluarga.png': 'Keluarga dan teman',
  'assets/modules/modul_05_percakapan.png': 'Percakapan sederhana',
};

const kModuleVideos = <String, String>{
  'assets/images/J.mp4': 'Video isyarat J',
  'assets/images/R.mp4': 'Video isyarat R',
  'assets/images/Y.mp4': 'Video isyarat Y',
};

bool isVideoPath(String? p) => (p ?? '').toLowerCase().endsWith('.mp4');

String? mediaLabel(String? path) =>
    kModuleArt[path] ?? kModuleVideos[path] ?? path;

Widget mediaThumb(String? path, {double size = 48}) {
  Widget icon(IconData i) =>
      Icon(i, color: AdminColors.primary, size: size * .5);
  Widget child;
  if (path == null || path.isEmpty) {
    child = icon(Icons.hide_image_outlined);
  } else if (isVideoPath(path)) {
    child = icon(Icons.play_circle_outline);
  } else {
    child = Image.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: 200,
      errorBuilder: (_, __, ___) => icon(Icons.broken_image_outlined),
    );
  }
  return ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Container(
      width: size,
      height: size,
      color: AdminColors.tint,
      alignment: Alignment.center,
      child: child,
    ),
  );
}

Future<String?> showMediaPickerSheet(
  BuildContext context, {
  String? current,
}) =>
    showAdminSheet<String>(
      context,
      (ctx) => AdminSheet(title: 'Pilih media', children: [
        _row(ctx, current, '', 'Tanpa media', null),
        const SizedBox(height: 12),
        Text('ILUSTRASI BAWAAN', style: AdminText.eyebrow()),
        for (final e in kModuleArt.entries)
          _row(ctx, current, e.key, e.value, 'Ilustrasi bawaan'),
        const SizedBox(height: 12),
        Text('VIDEO BAWAAN', style: AdminText.eyebrow()),
        for (final e in kModuleVideos.entries)
          _row(ctx, current, e.key, e.value, 'Video bawaan'),
      ]),
    );

Widget _row(BuildContext ctx, String? current, String path, String label,
    String? subtitle) {
  final selected = (current ?? '') == path;
  return Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    onTap: () => Navigator.pop(ctx, path),
    child: InkWell(
      onTap: () => Navigator.pop(ctx, path),
      child: SizedBox(
        height: 64,
        child: Row(
          children: [
            mediaThumb(path),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: AppText.base(
                          size: 15,
                          weight: selected ? FontWeight.w700 : FontWeight.w600,
                          color: selected
                              ? AdminColors.primary
                              : AdminColors.ink)),
                  if (subtitle != null)
                    Text(subtitle, style: AdminText.caption()),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: AdminColors.primary),
          ],
        ),
      ),
    ),
  );
}
