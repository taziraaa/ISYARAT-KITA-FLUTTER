import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/modul_service.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';
import 'lesson.dart';

/// Daftar modul user membaca sumber data Firestore yang sama dengan admin.
/// Dengan begitu, tombol "Modul Online" terpisah tidak lagi diperlukan.
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const UserStateMessage(
        icon: Icons.lock_outline_rounded,
        text: 'Silakan login terlebih dahulu.',
      );
    }

    final modulsStream =
        FirebaseFirestore.instance.collection('moduls').snapshots();
    final progressStream = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('progress')
        .snapshots();

    return UserPageBody(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        const UserReveal(
          index: 0,
          child: UserTabTitle(
            'Modul Pembelajaran',
            subtitle:
                'Pilih materi, pelajari langkah demi langkah, lalu uji pemahamanmu melalui kuis.',
          ),
        ),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: modulsStream,
          builder: (context, moduleSnapshot) {
            if (moduleSnapshot.hasError) {
              return const UserNotice(
                icon: Icons.cloud_off_rounded,
                text:
                    'Daftar modul belum dapat dimuat. Periksa koneksi internet lalu coba lagi.',
                error: true,
              );
            }
            if (!moduleSnapshot.hasData) {
              return const UserLoading(height: 160);
            }

            final docs = moduleSnapshot.data!.docs
                .where((doc) => ModulService.isPublished(doc.data()))
                .toList();
            docs.sort(_compareModuleDocs);

            if (docs.isEmpty) {
              return const UserNotice(
                icon: Icons.menu_book_outlined,
                text:
                    'Belum ada modul. Admin perlu menambahkan modul pembelajaran terlebih dahulu.',
              );
            }

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: progressStream,
              builder: (context, progressSnapshot) {
                if (!progressSnapshot.hasData && !progressSnapshot.hasError) {
                  return const UserLoading(height: 160);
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
                    UserReveal(
                      index: 1,
                      child: UserCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'PROGRES BELAJARMU',
                                        style: UserText.eyebrow(),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '$completedCount dari ${docs.length} modul',
                                        style: UserText.heading(),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${(ratio * 100).round()}%',
                                  style: UserText.base(
                                    size: 30,
                                    weight: FontWeight.w800,
                                    color: UserColors.primary,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            UserProgressBar(ratio, height: 10),
                            const SizedBox(height: 12),
                            Text(
                              progressSnapshot.hasError
                                  ? 'Progres belum dapat dimuat. Kamu tetap bisa membuka semua materi.'
                                  : '$completedCount dari ${docs.length} modul sudah memiliki hasil kuis.',
                              style: UserText.caption(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    UserReveal(
                      index: 2,
                      child: UserSectionHeader(
                        'Semua modul',
                        trailingText: '${docs.length} materi',
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < docs.length; i++)
                      UserReveal(
                        key: ValueKey('reveal-${docs[i].id}'),
                        index: i + 3,
                        child: _ModuleTimelineItem(
                          key: ValueKey(docs[i].id),
                          index: i,
                          isLast: i == docs.length - 1,
                          document: docs[i],
                          progress: progressByModule[docs[i].id],
                        ),
                      ),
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

/// Satu modul pada jalur belajar: penanda urutan di kiri, kartu di kanan.
class _ModuleTimelineItem extends StatelessWidget {
  final int index;
  final bool isLast;
  final QueryDocumentSnapshot<Map<String, dynamic>> document;
  final Map<String, dynamic>? progress;

  const _ModuleTimelineItem({
    super.key,
    required this.index,
    required this.isLast,
    required this.document,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = progress?['lastScore'] is num;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? UserColors.primary : Colors.white,
                    border: Border.all(
                      color: isDone ? UserColors.primary : UserColors.border,
                      width: 1.5,
                    ),
                  ),
                  child: isDone
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        )
                      : Text(
                          '${index + 1}',
                          style: UserText.base(
                            size: 12,
                            weight: FontWeight.w700,
                            color: UserColors.primary,
                          ),
                        ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: UserColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: _ModuleCard(
                index: index,
                document: document,
                isDone: isDone,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final int index;
  final QueryDocumentSnapshot<Map<String, dynamic>> document;
  final bool isDone;

  const _ModuleCard({
    required this.index,
    required this.document,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    final data = document.data();
    final title = (data['title'] ?? 'Modul ${index + 1}').toString();
    final description =
        (data['description'] ?? 'Materi pembelajaran BISINDO').toString();
    final assetPath = data['coverAsset']?.toString() ?? '';
    final hasCover = assetPath.isNotEmpty;

    final cover = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 84,
        height: 84,
        child: hasCover
            ? Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _coverFallback(index),
              )
            : _coverFallback(index),
      ),
    );

    return UserCard(
      padding: const EdgeInsets.all(12),
      radius: 18,
      borderColor: isDone ? UserColors.primary.withValues(alpha: 0.35) : null,
      onTap: () => Navigator.of(context).push(
        userRoute(LessonScreen(moduleId: document.id)),
      ),
      child: Row(
        children: [
          hasCover
              ? Hero(tag: 'modul-cover-${document.id}', child: cover)
              : cover,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MODUL ${(index + 1).toString().padLeft(2, '0')}',
                  style: UserText.eyebrow(),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: UserText.base(
                    size: 15.5,
                    weight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: UserText.caption(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Flexible(
                      child: isDone
                          ? const UserBadge(
                              'Selesai',
                              icon: Icons.check_rounded,
                              solid: true,
                            )
                          : const UserBadge('Siap dipelajari'),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: UserColors.primary,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
      color: UserColors.tint,
      alignment: Alignment.center,
      child: Icon(
        icons[index % icons.length],
        size: 36,
        color: UserColors.primary,
      ),
    );
  }
}
