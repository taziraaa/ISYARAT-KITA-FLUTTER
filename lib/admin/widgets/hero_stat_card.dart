import 'package:flutter/material.dart';

import '../../theme.dart';
import '../admin_theme.dart';
import 'stat_card.dart';

class HeroStatCard extends StatelessWidget {
  final int? published; // null = belum siap
  final int? total;
  final VoidCallback onReview;
  const HeroStatCard({
    super.key,
    required this.published,
    required this.total,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    final known = published != null && total != null;
    final drafts = known ? total! - published! : 0;
    final white = AppText.base(size: 13, color: Colors.white);
    return Semantics(
      container: true,
      label: known
          ? 'Modul terbit $published dari $total modul'
          : 'Modul terbit, memuat',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AdminColors.primary,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MODUL TERBIT', style: AdminText.eyebrow(color: Colors.white)),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                AnimatedCount(
                  value: published,
                  style: AdminText.hero().copyWith(color: Colors.white),
                ),
                const SizedBox(width: 8),
                Text(
                  !known
                      ? ''
                      : (total == 0 ? 'Belum ada modul' : 'dari $total modul'),
                  style: AppText.base(size: 16, color: Colors.white),
                ),
              ],
            ),
            if (known && total! > 0) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: published! / total!,
                  minHeight: 8,
                  backgroundColor: const Color(0x4DFFFFFF), // putih 30%
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              ),
              const SizedBox(height: 16),
              if (drafts > 0)
                Row(
                  children: [
                    Expanded(
                      child: Text('$drafts draft belum terlihat oleh user',
                          style: white),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: onReview,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 14),
                          child: Text('Tinjau draft',
                              style: AppText.base(
                                  size: 13,
                                  weight: FontWeight.w700,
                                  color: AdminColors.primary)),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        size: 18, color: Colors.white),
                    const SizedBox(width: 8),
                    Text('Semua modul sudah terbit', style: white),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
