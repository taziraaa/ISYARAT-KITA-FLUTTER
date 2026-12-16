import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../components/firebase_progress_card.dart';
import '../main.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';
import '../viewmodels/home_view_model.dart';
import '../viewmodels/load_status.dart';
import 'lesson.dart';

// MODEL MODUL UNTUK BERANDA
class _HomeModule {
  final String id;
  final String title;
  final String description;

  const _HomeModule({
    required this.id,
    required this.title,
    required this.description,
  });
}

// ───────────────────────── BERANDA ─────────────────────────

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();

    if (vm.userError) {
      return const UserStateMessage(
        icon: Icons.cloud_off_rounded,
        text: 'Gagal memuat profil pengguna.',
      );
    }
    if (!vm.userLoaded) return const UserLoading();

    if (vm.modulStatus == LoadStatus.error) {
      return const UserStateMessage(
        icon: Icons.cloud_off_rounded,
        text: 'Gagal memuat daftar modul.',
      );
    }
    if (vm.modulStatus == LoadStatus.loading) return const UserLoading();

    if (vm.progressError) {
      return const UserStateMessage(
        icon: Icons.cloud_off_rounded,
        text: 'Gagal memuat progres belajar.',
      );
    }
    if (!vm.progressLoaded) return const UserLoading();

    return _HomeContent(
      namaDepan: vm.firstName,
      daftarModul: [
        for (final m in vm.moduls)
          _HomeModule(
            id: m.id,
            title: m.title.isEmpty ? 'Tanpa Judul' : m.title,
            description: m.description,
          ),
      ],
      sudahDikerjakan: vm.completedIds,
    );
  }
}

// ───────────────────────── KONTEN BERANDA ─────────────────────────

class _HomeContent extends StatelessWidget {
  final String namaDepan;
  final List<_HomeModule> daftarModul;
  final Set<String> sudahDikerjakan;

  const _HomeContent({
    required this.namaDepan,
    required this.daftarModul,
    required this.sudahDikerjakan,
  });

  void _bukaModul(BuildContext context, _HomeModule modul) {
    Navigator.of(context).push(
      userRoute(LessonScreen(moduleId: modul.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Cari modul pertama yang kuisnya
    // belum dikerjakan.
    _HomeModule? modulAktif;

    for (final modul in daftarModul) {
      if (!sudahDikerjakan.contains(modul.id)) {
        modulAktif = modul;
        break;
      }
    }

    // Jika semua kuis pernah dikerjakan,
    // pilih modul pertama untuk diulang.
    final semuaDikerjakan = daftarModul.isNotEmpty && modulAktif == null;

    if (modulAktif == null && daftarModul.isNotEmpty) {
      modulAktif = daftarModul.first;
    }

    final modulLain = daftarModul
        .where((modul) => modul.id != modulAktif?.id)
        .take(2)
        .toList();

    final jumlahDikerjakan =
        daftarModul.where((modul) => sudahDikerjakan.contains(modul.id)).length;

    final nomorAktif =
        modulAktif == null ? 0 : daftarModul.indexOf(modulAktif) + 1;

    return UserPageBody(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        // HEADER
        UserReveal(
          index: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const UserLogoLockup(),
              Semantics(
                button: true,
                label: 'Buka profil',
                child: InkResponse(
                  onTap: () => MainShell.goToTab(context, 3),
                  radius: 28,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: UserAvatar(name: namaDepan, size: 44),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        UserReveal(
          index: 1,
          child: UserHeroCard(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat datang, $namaDepan',
                  style: UserText.body(
                    size: 15,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Yuk, belajar lagi!',
                  style: UserText.display(color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Satu isyarat, selangkah lebih dekat.',
                  style: UserText.body(
                    size: 14,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // PROGRES DARI FIREBASE
        const UserReveal(index: 2, child: FirebaseProgressCard()),

        const SizedBox(height: 16),

        // MODUL YANG DIREKOMENDASIKAN
        if (modulAktif != null)
          UserReveal(
            index: 3,
            child: UserCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      UserBadge(
                        semuaDikerjakan
                            ? 'BELAJAR KEMBALI'
                            : 'REKOMENDASI BELAJAR',
                        icon: Icons.auto_stories_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'MODUL $nomorAktif',
                    style: UserText.eyebrow(),
                  ),
                  const SizedBox(height: 6),
                  Text(modulAktif.title, style: UserText.title()),
                  const SizedBox(height: 8),
                  Text(
                    modulAktif.description.isEmpty
                        ? 'Pelajari materi BISINDO '
                            'pada modul ini.'
                        : modulAktif.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: UserText.body(size: 14),
                  ),
                  const SizedBox(height: 18),
                  UserPrimaryButton(
                    semuaDikerjakan ? 'Ulangi Belajar' : 'Lanjutkan Belajar',
                    icon: Icons.arrow_forward_rounded,
                    onTap: () => _bukaModul(context, modulAktif!),
                  ),
                ],
              ),
            ),
          ),

        if (modulAktif == null)
          const UserReveal(
            index: 3,
            child: UserNotice(
              icon: Icons.info_outline_rounded,
              text: 'Belum ada modul pembelajaran tersedia.',
            ),
          ),

        const SizedBox(height: 28),

        // DAFTAR MODUL
        UserReveal(
          index: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserSectionHeader(
                'Modul belajarmu',
                actionLabel: 'Lihat semua',
                onAction: () => MainShell.goToTab(context, 1),
              ),
              Text(
                '$jumlahDikerjakan dari '
                '${daftarModul.length} modul '
                'sudah dikerjakan kuisnya.',
                style: UserText.caption(),
              ),
              const SizedBox(height: 14),
              if (modulLain.isNotEmpty)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var k = 0; k < modulLain.length; k++) ...[
                        if (k > 0) const SizedBox(width: 12),
                        Expanded(
                          child: _MiniModuleCard(
                            modul: modulLain[k],
                            number: daftarModul.indexOf(modulLain[k]) + 1,
                            sudahDikerjakan:
                                sudahDikerjakan.contains(modulLain[k].id),
                            onTap: () => _bukaModul(context, modulLain[k]),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── KARTU MODUL KECIL ─────────────────────────

class _MiniModuleCard extends StatelessWidget {
  final _HomeModule modul;
  final int number;
  final bool sudahDikerjakan;
  final VoidCallback onTap;

  const _MiniModuleCard({
    required this.modul,
    required this.number,
    required this.sudahDikerjakan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return UserCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('MODUL $number', style: UserText.eyebrow()),
              Icon(
                sudahDikerjakan
                    ? Icons.check_circle_rounded
                    : Icons.menu_book_outlined,
                size: 20,
                color: UserColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              modul.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: UserText.base(
                size: 15,
                weight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            sudahDikerjakan ? 'Kuis sudah dikerjakan' : 'Belum dikerjakan',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: UserText.caption(),
          ),
        ],
      ),
    );
  }
}
