import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import '../services/modul_service.dart';
import 'lesson.dart';

/// Daftar modul user membaca sumber data Firestore yang sama dengan admin.
/// Dengan begitu, tombol "Modul Online" terpisah tidak lagi diperlukan.
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text('Silakan login terlebih dahulu.'));
    }

    final modulsStream =
        FirebaseFirestore.instance.collection('moduls').snapshots();
    final progressStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .snapshots();

    return PageBody(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        const TabTitle('Modul Pembelajaran'),
        Text(
          'Pilih materi, pelajari langkah demi langkah, lalu uji pemahamanmu melalui kuis.',
          style: AppText.bodyText(size: 14),
        ),
        const SizedBox(height: 18),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: modulsStream,
          builder: (context, moduleSnapshot) {
            if (moduleSnapshot.hasError) {
              return const _MessageCard(
                icon: Icons.cloud_off_outlined,
                text:
                    'Daftar modul belum dapat dimuat. Periksa koneksi internet lalu coba lagi.',
              );
            }
            if (!moduleSnapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final docs = moduleSnapshot.data!.docs
                .where((doc) => ModulService.isPublished(doc.data()))
                .toList();
            docs.sort(_compareModuleDocs);

            if (docs.isEmpty) {
              return const _MessageCard(
                icon: Icons.menu_book_outlined,
                text:
                    'Belum ada modul. Admin perlu menambahkan modul pembelajaran terlebih dahulu.',
              );
            }

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: progressStream,
              builder: (context, progressSnapshot) {
                if (!progressSnapshot.hasData && !progressSnapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final progressByModule = <String, Map<String, dynamic>>{
                  for (final item in progressSnapshot.data?.docs ?? [])
                    item.id: item.data(),
                };
                final completedCount = docs.where((doc) {
                  final score = progressByModule[doc.id]?['lastScore'];
                  return score is num;
                }).length;
                final ratio = docs.isEmpty ? 0.0 : completedCount / docs.length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.tintBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Progres belajarmu', style: AppText.label()),
                              Text(
                                '${(ratio * 100).round()}%',
                                style: AppText.base(
                                  size: 22,
                                  weight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 9,
                              backgroundColor: Colors.white,
                              valueColor: const AlwaysStoppedAnimation(
                                AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            progressSnapshot.hasError
                                ? 'Progres belum dapat dimuat. Kamu tetap bisa membuka semua materi.'
                                : '$completedCount dari ${docs.length} modul sudah memiliki hasil kuis.',
                            style: AppText.caption(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Semua modul', style: AppText.section()),
                        Text('${docs.length} materi', style: AppText.caption()),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < docs.length; i++) ...[
                      _ModuleCard(
                        key: ValueKey(docs[i].id),
                        index: i,
                        document: docs[i],
                        progress: progressByModule[docs[i].id],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  static int _compareModuleDocs(
    QueryDocumentSnapshot<Map<String, dynamic>> a,
    QueryDocumentSnapshot<Map<String, dynamic>> b,
  ) {
    int orderOf(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
      final data = doc.data();
      final order = data['order'];
      if (order is num) return order.toInt();
      final match = RegExp(r'(?:modul-)?(\d+)$').firstMatch(doc.id);
      return match == null ? 9999 : int.parse(match.group(1)!);
    }

    final byOrder = orderOf(a).compareTo(orderOf(b));
    if (byOrder != 0) return byOrder;
    return (a.data()['title'] ?? '').toString().compareTo(
          (b.data()['title'] ?? '').toString(),
        );
  }
}

class _ModuleCard extends StatelessWidget {
  final int index;
  final QueryDocumentSnapshot<Map<String, dynamic>> document;
  final Map<String, dynamic>? progress;

  const _ModuleCard({
    super.key,
    required this.index,
    required this.document,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final data = document.data();
    final title = (data['title'] ?? 'Modul ${index + 1}').toString();
    final description =
        (data['description'] ?? 'Materi pembelajaran BISINDO').toString();
    final assetPath = data['coverAsset']?.toString();
    final score = progress?['lastScore'];
    final isDone = score is num;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(
        milliseconds: 280 + (index * 55).clamp(0, 330).toInt(),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: child,
        ),
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => LessonScreen(moduleId: document.id),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDone ? AppColors.tintBorder : AppColors.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: 0.035),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 104,
                    height: 104,
                    child: assetPath != null && assetPath.isNotEmpty
                        ? Image.asset(
                            assetPath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _coverFallback(index),
                          )
                        : _coverFallback(index),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MODUL ${(index + 1).toString().padLeft(2, '0')}',
                        style: AppText.eyebrow(color: AppColors.primary),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.base(size: 16, weight: FontWeight.w800),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption(),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isDone
                                  ? const Color(0xFFE7F5EE)
                                  : AppColors.tint,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isDone ? 'Selesai' : 'Siap dipelajari',
                              style: AppText.base(
                                size: 11,
                                weight: FontWeight.w700,
                                color: isDone
                                    ? const Color(0xFF277A50)
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _coverFallback(int index) {
    const icons = [
      Icons.text_fields_rounded,
      Icons.chat_bubble_outline_rounded,
      Icons.schedule_rounded,
      Icons.people_alt_outlined,
      Icons.forum_outlined,
    ];
    return Container(
      color: AppColors.tint,
      alignment: Alignment.center,
      child: Icon(
        icons[index % icons.length],
        size: 42,
        color: AppColors.primary,
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MessageCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.field,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: AppText.bodyText())),
          ],
        ),
      );
}
