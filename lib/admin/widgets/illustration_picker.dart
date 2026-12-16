import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';
import 'dashed_box.dart';

class IllustrationOption {
  final String label;
  final String path;
  final IconData? icon; // null = teks "Abc"
  const IllustrationOption(this.label, this.path, this.icon);
}

const kModulIllustrations = <IllustrationOption>[
  IllustrationOption(
      'Abjad dan ejaan', 'assets/modules/modul_01_abjad.png', null),
  IllustrationOption('Sapaan dan kosakata',
      'assets/modules/modul_02_sapaan.png', Icons.chat_bubble_outline),
  IllustrationOption('Angka dan waktu',
      'assets/modules/modul_03_angka_waktu.png', Icons.event_note_outlined),
  IllustrationOption('Keluarga dan teman',
      'assets/modules/modul_04_keluarga.png', Icons.group_outlined),
  IllustrationOption('Percakapan sederhana',
      'assets/modules/modul_05_percakapan.png', Icons.forum_outlined),
];

/// Ikon untuk path ilustrasi. Path kosong/tak dikenal = ikon buku.
Widget illustrationIcon(
  String? path, {
  double size = 24,
  Color color = AdminColors.primary,
}) {
  for (final o in kModulIllustrations) {
    if (o.path == path) {
      return o.icon == null
          ? Text('Abc',
              style: AppText.base(
                  size: size * .7, weight: FontWeight.w800, color: color))
          : Icon(o.icon, size: size, color: color);
    }
  }
  return Icon(Icons.menu_book_outlined, size: size, color: color);
}

class IllustrationPicker extends StatelessWidget {
  final String? value; // null = tanpa ilustrasi
  final ValueChanged<String?> onChanged;
  const IllustrationPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final none = value == null || value!.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: Text('ILUSTRASI SAMPUL', style: AdminText.eyebrow())),
            Text('${kModulIllustrations.length} pilihan',
                style: AdminText.caption()),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(builder: (context, c) {
          final w = (c.maxWidth - 16) / 3;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in kModulIllustrations)
                SizedBox(width: w, child: _tile(o, o.path == value)),
            ],
          );
        }),
        const SizedBox(height: 12),
        Semantics(
          button: true,
          selected: none,
          label: 'Tanpa ilustrasi',
          excludeSemantics: true,
          onTap: () => onChanged(null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onChanged(null),
            child: DashedBox(
              color: none ? AdminColors.primary : AdminColors.tintBorder,
              fill: none ? AdminColors.tint : null,
              child: SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.block,
                        size: 18,
                        color:
                            none ? AdminColors.primary : AdminColors.inkMuted),
                    const SizedBox(width: 8),
                    Text(
                      'Tanpa ilustrasi',
                      style: AppText.base(
                        size: 14,
                        weight: none ? FontWeight.w700 : FontWeight.w500,
                        color:
                            none ? AdminColors.primary : AdminColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tile(IllustrationOption o, bool selected) => Semantics(
        button: true,
        selected: selected,
        label: o.label,
        excludeSemantics: true,
        onTap: () => onChanged(o.path),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(o.path),
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AdminColors.tint,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            selected ? AdminColors.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: illustrationIcon(o.path, size: 28),
                  ),
                  if (selected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: AdminColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check,
                            size: 12, color: Colors.white),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                o.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.base(
                  size: 12,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AdminColors.primary : AdminColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      );
}
