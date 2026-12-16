import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/modul.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';
import '../viewmodels/load_status.dart';
import '../viewmodels/modul_list_view_model.dart';
import 'lesson.dart';

/// Daftar modul user membaca sumber data Firestore yang sama dengan admin.
/// Dengan begitu, tombol "Modul Online" terpisah tidak lagi diperlukan.
class ModulesScreen extends StatelessWidget {
  const ModulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ModulListViewModel>();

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
        ..._body(vm),
      ],
    );
  }

  List<Widget> _body(ModulListViewModel vm) {
    switch (vm.status) {
      case LoadStatus.error:
        return const [
          UserNotice(
            icon: Icons.cloud_off_rounded,
            text:
                'Daftar modul belum dapat dimuat. Periksa koneksi internet lalu coba lagi.',
            error: true,
          ),
        ];
      case LoadStatus.loading:
        return const [UserLoading(height: 160)];
      case LoadStatus.empty:
        return const [
          UserNotice(
            icon: Icons.menu_book_outlined,
            text:
                'Belum ada modul. Admin perlu menambahkan modul pembelajaran terlebih dahulu.',
          ),
        ];
      case LoadStatus.data:
        break;
    }

    // Progres masih dimuat (dan belum gagal): tampilkan loading.
    if (!vm.progressLoaded && !vm.progressError) {
      return const [UserLoading(height: 160)];
    }

    final moduls = vm.moduls;
    final completedCount = vm.completedCount;
    final ratio = moduls.isEmpty ? 0.0 : completedCount / moduls.length;

    return [
      Column(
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PROGRES BELAJARMU',
                              style: UserText.eyebrow(),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$completedCount dari ${moduls.length} modul',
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
                    vm.progressError
                        ? 'Progres belum dapat dimuat. Kamu tetap bisa membuka semua materi.'
                        : '$completedCount dari ${moduls.length} modul sudah memiliki hasil kuis.',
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
              trailingText: '${moduls.length} materi',
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < moduls.length; i++)
            UserReveal(
              key: ValueKey('reveal-${moduls[i].id}'),
              index: i + 3,
              child: _ModuleTimelineItem(
                key: ValueKey(moduls[i].id),
                index: i,
                isLast: i == moduls.length - 1,
                modul: moduls[i],
                isDone: vm.isCompleted(moduls[i].id),
              ),
            ),
        ],
      ),
    ];
  }
}

/// Satu modul pada jalur belajar: penanda urutan di kiri, kartu di kanan.
class _ModuleTimelineItem extends StatelessWidget {
  final int index;
  final bool isLast;
  final Modul modul;
  final bool isDone;

  const _ModuleTimelineItem({
    super.key,
    required this.index,
    required this.isLast,
    required this.modul,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {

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
                modul: modul,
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
  final Modul modul;
  final bool isDone;

  const _ModuleCard({
    required this.index,
    required this.modul,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    final title = modul.title.isEmpty ? 'Modul ${index + 1}' : modul.title;
    final description = modul.description.isEmpty
        ? 'Materi pembelajaran BISINDO'
        : modul.description;
    final assetPath = modul.coverAsset ?? '';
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
        userRoute(LessonScreen(moduleId: modul.id)),
      ),
      child: Row(
        children: [
          hasCover
              ? Hero(tag: 'modul-cover-${modul.id}', child: cover)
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
