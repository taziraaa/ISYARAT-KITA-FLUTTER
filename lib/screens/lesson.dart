import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../asset_video_player.dart';
import '../components/youtube_video.dart';
import '../repositories/modul_repository.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';
import '../viewmodels/lesson_view_model.dart';
import 'cloud_quiz.dart';

class LessonScreen extends StatelessWidget {
  final String? moduleId;
  final int? moduleIndex;

  const LessonScreen({super.key, this.moduleId, this.moduleIndex})
      : assert(
          moduleId != null || moduleIndex != null,
          'Harus mengisi moduleId atau moduleIndex',
        );

  String get id {
    if (moduleId != null) return moduleId!;

    return 'modul-${((moduleIndex ?? 0) + 1).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<LessonViewModel>(
        // Satu ViewModel per layar; berhenti berlangganan saat layar ditutup.
        create: (c) => LessonViewModel(
          modulId: id,
          moduls: c.read<ModulRepository>(),
        ),
        child: _LessonView(id: id),
      );
}

class _LessonView extends StatelessWidget {
  final String id;
  const _LessonView({required this.id});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LessonViewModel>();

    return UserScaffold(
      body: Column(
        children: [
          const UserBackHeader('Materi Pembelajaran'),
          Expanded(child: _content(context, vm)),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, LessonViewModel vm) {
    if (vm.modulError) {
      return const UserStateMessage(
        icon: Icons.cloud_off_rounded,
        text: 'Gagal memuat data modul.',
      );
    }

    final modul = vm.modul;

    if (modul == null) {
      if (!vm.modulMissing) return const UserLoading();
      return const UserStateMessage(
        icon: Icons.wifi_off_rounded,
        text: 'Modul belum tersedia. Periksa koneksi internet.',
      );
    }

    if (!modul.published) {
      return const UserStateMessage(
        icon: Icons.visibility_off_outlined,
        text: 'Modul ini belum dipublikasikan.',
      );
    }

    if (vm.materiError != null) {
      return UserStateMessage(
        icon: Icons.error_outline_rounded,
        text: 'Gagal memuat materi: ${vm.materiError}',
      );
    }

    final materi = vm.materi;
    if (materi == null) return const UserLoading();

    final judul = modul.title.isEmpty ? 'Modul' : modul.title;
    final deskripsi = modul.description;
    final coverAsset = modul.coverAsset ?? '';
    final daftarMateri = materi.items;

    return UserPageBody(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        UserReveal(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: UserBadge(
                  '${daftarMateri.length} MATERI',
                  icon: Icons.auto_stories_rounded,
                ),
              ),
              const SizedBox(height: 14),
              Text(judul, style: UserText.display()),
              if (deskripsi.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(deskripsi, style: UserText.body()),
              ],
            ],
          ),
        ),
        if (coverAsset.isNotEmpty) ...[
          const SizedBox(height: 20),
          UserReveal(
            index: 1,
            child: Hero(
              tag: 'modul-cover-$id',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(UserRadius.card),
                child: Image.asset(
                  coverAsset,
                  width: double.infinity,
                  height: 190,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        if (daftarMateri.isEmpty)
          UserReveal(
            index: 2,
            child: UserNotice(
              icon: Icons.info_outline_rounded,
              text: materi.fromCache
                  ? 'Materi belum tersedia. Sambungkan ke internet '
                      'untuk memuatnya.'
                  : 'Belum ada materi pada modul ini.',
            ),
          ),
        for (var i = 0; i < daftarMateri.length; i++)
          UserReveal(
            key: ValueKey('materi-${daftarMateri[i].id}'),
            index: i + 2,
            child: _MateriSection(
              number: i + 1,
              images: daftarMateri[i].images,
              title: daftarMateri[i].title,
              body: daftarMateri[i].body,
              assetPath: daftarMateri[i].assetPath,
              youtubeUrl: daftarMateri[i].youtubeUrl,
            ),
          ),
        const SizedBox(height: 4),
        const UserNotice(
          icon: Icons.lightbulb_outline_rounded,
          title: 'Petunjuk Belajar',
          text: 'Pelajari materi dengan '
              'saksama sebelum mengerjakan '
              'kuis pembelajaran.',
        ),
        const SizedBox(height: 20),

        // Kuis mengambil soal dari subkoleksi Firestore modul ini.
        UserPrimaryButton(
          'Kuis Pembelajaran',
          icon: Icons.arrow_forward_rounded,
          onTap: () {
            Navigator.of(context).push(
              userRoute(
                CloudQuizScreen(modulId: id, modulTitle: judul),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _MateriSection extends StatelessWidget {
  final int number;
  final String title;
  final String body;
  final String? assetPath;
  final String? youtubeUrl;
  final List<Uint8List> images;

  const _MateriSection({
    required this.number,
    required this.title,
    required this.body,
    this.assetPath,
    this.youtubeUrl,
    this.images = const [],
  });

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    final youtube = youtubeUrl;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: UserCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: UserColors.tint,
                  ),
                  child: Text(
                    '$number',
                    style: UserText.base(
                      size: 13,
                      weight: FontWeight.w800,
                      color: UserColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('MATERI $number', style: UserText.eyebrow()),
              ],
            ),
            const SizedBox(height: 12),
            Text(title, style: UserText.title()),
            if (path != null && path.isNotEmpty) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: path.toLowerCase().endsWith('.mp4')
                    ? AssetVideoPlayer(assetPath: path)
                    : Image.asset(
                        path,
                        width: double.infinity,
                        height: 160,
                        fit: BoxFit.cover,
                        semanticLabel: 'Ilustrasi $title',
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
              ),
            ],
            if (youtube != null && youtube.isNotEmpty) ...[
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: YoutubeVideo(key: ValueKey(youtube), url: youtube),
              ),
            ],
            if (images.isNotEmpty) const SizedBox(height: 14),
            for (final bytes in images)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(
                    bytes,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    semanticLabel: 'Ilustrasi $title',
                    errorBuilder: (_, __, ___) => Text(
                        'Gambar tidak dapat dimuat',
                        style: UserText.caption()),
                  ),
                ),
              ),
            const SizedBox(height: 4),
            Text(body, style: UserText.body()),
          ],
        ),
      ),
    );
  }
}
