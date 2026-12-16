import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../admin_theme.dart';
import 'illustration_picker.dart';
import 'pill_switch.dart';
import 'status_chip.dart';

class ModuleCard extends StatelessWidget {
  final String title;
  final String? coverAsset;
  final bool published;
  final int? materi; // null = belum dimuat
  final int? soal;
  final VoidCallback onTap;
  final VoidCallback onMenu;
  final Future<void> Function(bool next) onToggle;
  const ModuleCard({
    super.key,
    required this.title,
    required this.coverAsset,
    required this.published,
    required this.materi,
    required this.soal,
    required this.onTap,
    required this.onMenu,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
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
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AdminColors.tint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: illustrationIcon(coverAsset, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AdminText.cardTitle()),
                          const SizedBox(height: 2),
                          Text(
                            '${materi ?? '—'} materi · ${soal ?? '—'} soal',
                            style: AdminText.caption(),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Menu modul $title',
                      constraints:
                          const BoxConstraints(minWidth: 48, minHeight: 48),
                      onPressed: onMenu,
                      icon: const Icon(Icons.more_vert, color: AdminColors.ink),
                    ),
                  ],
                ),
                if (soal == 0) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AdminColors.warnBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 18, color: AdminColors.warnText),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            published
                                ? 'Modul sudah terbit tetapi belum ada soal kuis.'
                                : 'Belum ada soal kuis. Tambahkan sebelum terbit.',
                            style: AppText.base(
                                size: 13, color: AdminColors.warnText),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Divider(height: 1, color: AdminColors.border),
                const SizedBox(height: 4),
                Row(
                  children: [
                    published
                        ? const StatusChip.published()
                        : const StatusChip.draft(),
                    const Spacer(),
                    Text('Tampil ke user', style: AdminText.caption()),
                    const SizedBox(width: 8),
                    PillSwitch(
                      value: published,
                      onChanged: onToggle,
                      semanticLabel: 'Tampilkan modul $title ke user',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
