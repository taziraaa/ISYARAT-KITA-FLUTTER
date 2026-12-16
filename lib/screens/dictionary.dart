import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../admin/admin_data.dart';
import '../asset_video_player.dart';
import '../data.dart';
import '../services/kamus_service.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';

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

  void _open(Word w) =>
      Navigator.of(context).push(userRoute(WordDetailScreen(word: w)));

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

    return UserPageBody(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        const UserReveal(
          index: 0,
          child: UserTabTitle(
            'Kamus BISINDO',
            subtitle: 'Temukan kosakata, pahami isyaratnya.',
          ),
        ),
        UserReveal(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SearchField(
                controller: _controller,
                onChanged: (_) => setState(() {}),
                onClear: () => setState(_controller.clear),
              ),
              if (!searching) ...[
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(UserRadius.card),
                  child: Image.asset(
                    'assets/modules/kamus_abjad.png',
                    width: double.infinity,
                    height: 116,
                    fit: BoxFit.cover,
                    semanticLabel: 'Ilustrasi indeks abjad A sampai Z',
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        if (!searching)
          UserReveal(
            key: const ValueKey('kamus-huruf'),
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pilih huruf A–Z', style: UserText.label()),
                const SizedBox(height: 4),
                const SizedBox(height: 12),
                GridView.extent(
                  maxCrossAxisExtent: 52,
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
              ],
            ),
          ),
        if (!searching) const SizedBox(height: 28),
        if (searching && RegExp(r'[A-Za-z]').hasMatch(_query)) ...[
          Text(_query.toUpperCase(), style: UserText.title()),
          const SizedBox(height: 14),
          _IsiKata(_query),
          const SizedBox(height: 28),
        ],
        if (!searching || results.isNotEmpty) ...[
          UserSectionHeader(
            searching ? 'Kosakata terkait' : 'Kosakata huruf $_letter',
            trailingText: '${results.length} kata',
          ),
          const SizedBox(height: 12),
        ],
        if (results.isEmpty && !searching)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Belum ada kosakata untuk huruf $_letter.',
                style: UserText.caption(),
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
    return AnimatedContainer(
      duration: userDuration(context, kUserFast),
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(UserRadius.field),
        border: Border.all(
          color: hasText ? UserColors.primary : UserColors.border,
          width: hasText ? 1.6 : 1.2,
        ),
      ),
      padding: const EdgeInsets.only(left: 16, right: 6),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 22, color: UserColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              cursorColor: UserColors.primary,
              style: UserText.base(size: 15),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Cari kosakata...',
                hintStyle: UserText.base(size: 15, color: UserColors.muted),
                isCollapsed: true,
              ),
            ),
          ),
          if (hasText)
            IconButton(
              tooltip: 'Hapus pencarian',
              onPressed: onClear,
              icon: const Icon(
                Icons.close_rounded,
                size: 20,
                color: UserColors.body,
              ),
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
    return Semantics(
      button: true,
      selected: selected,
      label: 'Huruf $letter',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UserRadius.field),
        child: AnimatedContainer(
          duration: userDuration(context, kUserFast),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? UserColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(UserRadius.field),
            border: Border.all(
              color: selected ? UserColors.primary : UserColors.border,
            ),
          ),
          child: Text(
            letter,
            style: UserText.base(
              size: 17,
              weight: FontWeight.w800,
              color: selected ? Colors.white : UserColors.ink,
            ),
          ),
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
  Widget build(BuildContext context) => UserCard(
        radius: 16,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: UserColors.tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                word.letter,
                style: UserText.base(
                  size: 20,
                  weight: FontWeight.w800,
                  color: UserColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    word.word,
                    style: UserText.base(size: 16, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    word.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: UserText.caption(),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 24,
              color: UserColors.primary,
            ),
          ],
        ),
      );
}

// ───────────────────────── Word detail ─────────────────────────

class WordDetailScreen extends StatelessWidget {
  final Word word;
  const WordDetailScreen({super.key, required this.word});

  @override
  Widget build(BuildContext context) => UserScaffold(
        body: Column(
          children: [
            const UserBackHeader('Detail Kata'),
            Expanded(
              child: UserPageBody(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                children: [
                  UserReveal(
                    index: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: UserBadge(word.category.toUpperCase()),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          word.word.toUpperCase(),
                          style: UserText.base(
                            size: 34,
                            weight: FontWeight.w800,
                            height: 1.1,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  UserReveal(index: 1, child: _IsiKata(word.word)),
                  const SizedBox(height: 22),
                  const UserReveal(
                    index: 2,
                    child: UserNotice(
                      icon: Icons.lightbulb_outline_rounded,
                      title: 'Tips mengeja',
                      text:
                          'Eja dengan tempo konsisten. Beri jeda singkat antarhuruf dan pastikan kedua tangan terlihat jelas.',
                    ),
                  ),
                  const SizedBox(height: 22),
                  UserOutlineButton(
                    'Kembali ke Kamus',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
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
            Text('Gerakan Per Kata', style: UserText.heading()),
            const SizedBox(height: 10),
            if (gambar != null)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(UserRadius.card),
                  border: Border.all(color: UserColors.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(
                    gambar,
                    height: 220,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                  ),
                ),
              )
            else
              Container(
                height: 120,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: UserColors.tint,
                  borderRadius: BorderRadius.circular(UserRadius.card),
                ),
                child: Text(
                  'Asset belum ditambahkan',
                  style: UserText.caption(),
                ),
              ),
            const SizedBox(height: 24),
            Text('Ejaan Per Huruf', style: UserText.heading()),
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
                          errorBuilder: (_, __, ___) => _fallbackLetter(),
                        )
                      : (spellAssets[letter] != null
                          ? UserSignImage(
                              spellAssets[letter]!,
                              radius: 12,
                            )
                          : _fallbackLetter()),
            ),
          );
        }

        return UserCard(
          radius: 16,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    letter,
                    style: UserText.base(
                      size: 22,
                      weight: FontWeight.w800,
                      color: UserColors.primary,
                    ),
                  ),
                  Text('EJAAN', style: UserText.eyebrow(color: UserColors.body)),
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
      color: UserColors.tint,
      alignment: Alignment.center,
      child: Text(
        letter,
        style: UserText.base(
          size: 48,
          weight: FontWeight.w800,
          color: UserColors.primary,
        ),
      ),
    );
  }
}
