import 'dart:typed_data';
import '../services/module_media.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../asset_video_player.dart';
import '../components/youtube_video.dart';
import '../services/modul_service.dart';
import 'cloud_quiz.dart';
import '../theme.dart';
import '../widgets.dart';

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
  Widget build(BuildContext context) {
    final modulRef = FirebaseFirestore.instance.collection('moduls').doc(id);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const BackHeader('Materi Pembelajaran'),
            Expanded(
              child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: modulRef.snapshots(),
                builder: (context, modulSnapshot) {
                  if (modulSnapshot.hasError) {
                    return const Center(
                      child: Text('Gagal memuat data modul.'),
                    );
                  }

                  if (!modulSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final modulData = modulSnapshot.data!.data();

                  if (modulData == null) {
                    return const Center(
                      child: Text(
                        'Modul belum tersedia. Periksa koneksi internet.',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  if (!ModulService.isPublished(modulData)) {
                    return const Center(
                      child: Text('Modul ini belum dipublikasikan.'),
                    );
                  }

                  final judul = modulData['title']?.toString() ?? 'Modul';

                  final deskripsi = modulData['description']?.toString() ?? '';
                  final coverAsset = modulData['coverAsset']?.toString();

                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: modulRef
                      .collection('materi')
                      .snapshots(includeMetadataChanges: true),
                    builder: (context, materiSnapshot) {
                      if (materiSnapshot.hasError) {
                        return Center(
                          child: Text(
                            'Gagal memuat materi: '
                            '${materiSnapshot.error}',
                          ),
                        );
                      }

                      if (!materiSnapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final daftarMateri = [...materiSnapshot.data!.docs]
                        ..sort((a, b) {
                          int orderOf(
                            QueryDocumentSnapshot<Map<String, dynamic>> doc,
                          ) {
                            final order = doc.data()['order'];
                            if (order is num) return order.toInt();
                            final match = RegExp(r'(?:materi-)?(\d+)$')
                                .firstMatch(doc.id);
                            return match == null
                                ? 9999
                                : int.parse(match.group(1)!);
                          }

                          return orderOf(a).compareTo(orderOf(b));
                        });

                      return PageBody(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: PillChip(
                              judul.toUpperCase(),
                              size: 11,
                              upper: true,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            judul,
                            style: AppText.base(
                              size: 28,
                              weight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(deskripsi, style: AppText.bodyText(size: 15)),
                          if (coverAsset != null && coverAsset.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.asset(
                                coverAsset,
                                width: double.infinity,
                                height: 190,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),

                          OutlinedCard(
                            radius: 14,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${daftarMateri.length} materi tersedia',
                                  style: AppText.base(
                                    size: 14,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Materi dibaca langsung '
                                  'dari Cloud Firestore.',
                                  style: AppText.caption(),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          if (daftarMateri.isEmpty)
                            InfoBox(
                              icon: Icons.info_outline,
                              text: materiSnapshot.data!.metadata.isFromCache
                                  ? 'Materi belum tersedia. Sambungkan ke internet '
                                      'untuk memuatnya.'
                                  : 'Belum ada materi pada modul ini.',
                            ),

                          for (var i = 0; i < daftarMateri.length; i++)
                            _MateriSection(
                              number: i + 1,
                              images: decodeModuleImages(daftarMateri[i].data()['images']),
                              title:
                                  daftarMateri[i].data()['title']?.toString() ??
                                      '',
                              body:
                                  daftarMateri[i].data()['body']?.toString() ??
                                      '',
                              assetPath: daftarMateri[i]
                                  .data()['assetPath']
                                  ?.toString(),
                                  youtubeUrl: daftarMateri[i]
                                    .data()['youtubeUrl']
                                    ?.toString(),
                            ),

                          const SizedBox(height: 20),

                          const TipCard(
                            title: 'Petunjuk Belajar',
                            text: 'Pelajari materi dengan '
                                'saksama sebelum mengerjakan '
                                'kuis pembelajaran.',
                          ),

                          const SizedBox(height: 20),

                          // Kuis mengambil soal dari subkoleksi Firestore modul ini.
                          PrimaryButton(
                            'Kuis Pembelajaran',
                            trailing: Icons.arrow_forward,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CloudQuizScreen(
                                    modulId: id,
                                    modulTitle: judul,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: OutlinedCard(
        radius: 14,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MATERI $number',
              style: AppText.eyebrow(color: AppColors.primary),
            ),
            const SizedBox(height: 10),
            Text(title, style: AppText.base(size: 20, weight: FontWeight.w700)),
            if (assetPath != null && assetPath!.isNotEmpty) ...[
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: assetPath!.toLowerCase().endsWith('.mp4')
                    ? AssetVideoPlayer(assetPath: assetPath!)
                    : Image.asset(
                        assetPath!,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                        semanticLabel: 'Ilustrasi $title',
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
              ),
            ],
            if (youtubeUrl != null && youtubeUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              YoutubeVideo(key: ValueKey(youtubeUrl), url: youtubeUrl!),
            ],
            const SizedBox(height: 12),
            for (final bytes in images)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Image.memory(bytes, height: 220, width: double.infinity, fit: BoxFit.contain, semanticLabel: 'Ilustrasi $title', errorBuilder: (_, __, ___) => const Text('Gambar tidak dapat dimuat'))),
            Text(body, style: AppText.bodyText(size: 15)),
          ],
        ),
      ),
    );
  }
}
