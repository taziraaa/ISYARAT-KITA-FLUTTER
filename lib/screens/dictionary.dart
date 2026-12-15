import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import '../asset_video_player.dart';
import '../admin/admin_data.dart';
import '../services/kamus_service.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  static const _letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  final _controller = TextEditingController();
  String _letter = 'A';

  @override
  void initState() {
    super.initState();
    adminStore.addListener(_refresh);
    KamusService.mulai();
  }

  void _refresh() => setState(() {});

  String get _query => _controller.text.trim();

  @override
  void dispose() {
    adminStore.removeListener(_refresh);
    _controller.dispose();
    super.dispose();
  }

  void _open(Word w) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => WordDetailScreen(word: w)));

  /// Kata bawaan + kata dari admin, tanpa dobel.
  List<Word> _semuaKata() {
    final bawaan = dictionary.map((w) => w.word.toLowerCase()).toSet();
    return [
      ...dictionary,
      for (final a in adminStore.assets)
        if (!a.isLetter && !bawaan.contains(a.key.toLowerCase()))
          Word(a.key, 'Kosakata'),
    ]..sort((a, b) => a.word.toLowerCase().compareTo(b.word.toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    final searching = _query.isNotEmpty;
    final cari = _query.toLowerCase();
    final results = _semuaKata().where((w) {
      if (!searching) return w.letter == _letter;
      final kata = w.word.toLowerCase();
      return kata.contains(cari) && kata != cari;
    }).toList();

    return PageBody(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        const TabTitle('Kamus BISINDO'),
        const SizedBox(height: 4),
        Text('Temukan kosakata, pahami isyaratnya.',
            style: AppText.bodyText(size: 15)),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'assets/modules/kamus_abjad.png',
            width: double.infinity,
            height: 116,
            fit: BoxFit.cover,
            semanticLabel: 'Ilustrasi indeks abjad A sampai Z',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Pilih huruf A–Z untuk melihat aset visual yang tersedia.',
          style: AppText.caption(),
        ),
        const SizedBox(height: 16),
        _SearchField(
          controller: _controller,
          onChanged: (_) => setState(() {}),
          onClear: () => setState(_controller.clear),
        ),
        const SizedBox(height: 16),
        if (!searching) ...[
          Text('Pilih huruf A–Z',
              style: AppText.base(size: 14, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final l in _letters.split(''))
                _LetterTile(
                  letter: l,
                  selected: l == _letter,
                  onTap: () => setState(() => _letter = l),
                ),
            ],
          ),
          const SizedBox(height: 26),
        ],
        if (searching && RegExp(r'[A-Za-z]').hasMatch(_query)) ...[
          Text(_query.toUpperCase(), style: AppText.section()),
          const SizedBox(height: 14),
          _IsiKata(_query),
          const SizedBox(height: 26),
        ],
        if (!searching || results.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(searching ? 'Kosakata terkait' : 'Kosakata huruf $_letter',
                  style: AppText.section()),
              Text('${results.length} kata', style: AppText.caption()),
            ],
          ),
          const SizedBox(height: 14),
        ],
        if (results.isEmpty && !searching)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Belum ada kosakata untuk huruf $_letter.',
                style: AppText.caption(),
              ),
            ),
          ),
        for (final w in results) ...[
          _WordTile(word: w, onTap: () => _open(w)),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  const _SearchField(
      {required this.controller,
      required this.onChanged,
      required this.onClear});

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.isNotEmpty;
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
            color: hasText ? AppColors.primary : AppColors.tintBorder,
            width: hasText ? 1.5 : 1),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.search, size: 26, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorColor: AppColors.primary,
              style: AppText.base(size: 16, color: AppColors.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Cari kosakata...',
                hintStyle: AppText.base(size: 16, color: AppColors.body),
                isCollapsed: true,
              ),
            ),
          ),
          if (hasText)
            InkResponse(
              onTap: onClear,
              child: const Icon(Icons.close, size: 24, color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}


class _LetterTile extends StatelessWidget {
  final String letter;
  final bool selected;
  final VoidCallback onTap;

  const _LetterTile({
    required this.letter,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: adminStore,
      builder: (context, _) {
        SignAsset? signAsset;

        for (final item in adminStore.assets) {
          if (item.key.toUpperCase() == letter.toUpperCase()) {
            signAsset = item;
            break;
          }
        }

        final path = signAsset?.path;
        final bytes = signAsset?.bytes;
        final isVideo = signAsset?.isVideo == true;

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? AppColors.primary
                    : AppColors.border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (bytes != null)
                        Image.memory(
                          bytes,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              _letterFallback(),
                        )
                      else if (path != null && !isVideo)
                        Image.asset(
                          path,
                          semanticLabel: 'Gambar isyarat BISINDO',
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              _letterFallback(),
                        )
                      else
                        _letterFallback(),
                      if (isVideo)
                        const Center(
                          child: Icon(
                            Icons.play_circle_fill,
                            size: 34,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    letter,
                    style: AppText.base(
                      size: 18,
                      weight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _letterFallback() {
    return Container(
      color: AppColors.tint,
      alignment: Alignment.center,
      child: Text(
        letter,
        style: AppText.base(
          size: 32,
          weight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}


class _WordTile extends StatelessWidget {
  final Word word;
  final VoidCallback onTap;
  const _WordTile({required this.word, required this.onTap});

  @override
  Widget build(BuildContext context) => OutlinedCard(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(word.letter,
                  style: AppText.base(
                      size: 22,
                      weight: FontWeight.w700,
                      color: AppColors.primary)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(word.word,
                      style: AppText.base(size: 17, weight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(word.subtitle, style: AppText.caption()),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 26, color: AppColors.primary),
          ],
        ),
      );
}

// ───────────────────────── Word detail ─────────────────────────

class WordDetailScreen extends StatelessWidget {
  final Word word;
  const WordDetailScreen({super.key, required this.word});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              const BackHeader('Detail Kata'),
              Expanded(
                child: PageBody(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: PillChip(word.category.toUpperCase(),
                          size: 11, upper: true),
                    ),
                    const SizedBox(height: 14),
                    Text(word.word.toUpperCase(),
                        style: AppText.base(
                            size: 32, weight: FontWeight.w800, height: 1.1)),
                    const SizedBox(height: 18),
                    _IsiKata(word.word),
                    const SizedBox(height: 22),
                    const TipCard(
                      title: 'Tips mengeja',
                      text:
                          'Eja dengan tempo konsisten. Beri jeda singkat antarhuruf dan pastikan kedua tangan terlihat jelas.',
                    ),
                    const SizedBox(height: 22),
                    OutlineButtonX('Kembali ke Kamus',
                        onTap: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// Gerakan per kata (dari admin) dan ejaan per huruf.
class _IsiKata extends StatelessWidget {
  final String teks;
  const _IsiKata(this.teks);

  @override
  Widget build(BuildContext context) {
    final letters = teks
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z]'), '')
        .split('')
        .take(30)
        .toList();

    return AnimatedBuilder(
      animation: adminStore,
      builder: (context, _) {
        Uint8List? gambar;
        for (final a in adminStore.assets) {
          if (!a.isLetter && a.key.toLowerCase() == teks.toLowerCase()) {
            gambar = a.bytes;
            break;
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Gerakan Per Kata', style: AppText.section()),
            const SizedBox(height: 10),
            if (gambar != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  gambar,
                  height: 220,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              )
            else
              Container(
                height: 120,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    Text('Asset belum ditambahkan', style: AppText.caption()),
              ),
            const SizedBox(height: 22),
            Text('Ejaan Per Huruf', style: AppText.section()),
            const SizedBox(height: 10),
            LayoutBuilder(builder: (context, c) {
              const gap = 14.0;
              final w = (c.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < letters.length; i++)
                    SizedBox(
                      key: ValueKey('$i-${letters[i]}'),
                      width: w,
                      child: _LetterCard(letter: letters[i]),
                    ),
                ],
              );
            }),
          ],
        );
      },
    );
  }
}



class _LetterCard extends StatelessWidget {
  final String letter;

  const _LetterCard({required this.letter});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: adminStore,
      builder: (context, _) {
        SignAsset? signAsset;

        for (final item in adminStore.assets) {
          if (item.key.toUpperCase() == letter.toUpperCase()) {
            signAsset = item;
            break;
          }
        }

        final path = signAsset?.path;
        final bytes = signAsset?.bytes;
        final isVideo = signAsset?.isVideo == true;

        Widget media;

        if (isVideo && path != null) {
          media = ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AssetVideoPlayer(assetPath: path),
          );
        } else {
          media = AspectRatio(
            aspectRatio: 157 / 159,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: bytes != null
                  ? Image.memory(
                      bytes,
                      fit: BoxFit.contain,
                      width: double.infinity,
                    )
                  : path != null
                      ? Image.asset(
                          path,
                          fit: BoxFit.contain,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) =>
                              _fallbackLetter(),
                        )
                      : (spellAssets[letter] != null
                          ? SignImage(
                              spellAssets[letter]!,
                              radius: 12,
                            )
                          : _fallbackLetter()),
            ),
          );
        }

        return OutlinedCard(
          radius: 14,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    letter,
                    style: AppText.base(
                      size: 24,
                      weight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'EJAAN',
                    style: AppText.eyebrow(size: 11),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              media,
            ],
          ),
        );
      },
    );
  }

  Widget _fallbackLetter() {
    return Container(
      color: AppColors.tint,
      alignment: Alignment.center,
      child: Text(
        letter,
        style: AppText.base(
          size: 48,
          weight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

