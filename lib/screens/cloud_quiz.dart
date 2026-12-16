import 'package:flutter/material.dart';

import '../services/progress_service.dart';
import '../services/quiz_service.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';

export '../services/quiz_service.dart' show OnlineQuestion;

class CloudQuizScreen extends StatefulWidget {
  final String modulId;
  final String modulTitle;
  final QuizService? quizService;
  final ProgressService? progressService;

  const CloudQuizScreen({
    super.key,
    required this.modulId,
    required this.modulTitle,
    this.quizService,
    this.progressService,
  });

  @override
  State<CloudQuizScreen> createState() => _CloudQuizScreenState();
}

class _CloudQuizScreenState extends State<CloudQuizScreen> {
  late final Future<List<OnlineQuestion>> _futureSoal;

  final List<int> _jawaban = [];

  int _nomor = 0;
  bool _menyimpan = false;
  bool _selesai = false;

  int _nilaiAkhir = 0;
  int _jumlahBenar = 0;

  @override
  void initState() {
    super.initState();
    _futureSoal =
        (widget.quizService ?? QuizService()).ambilSoal(widget.modulId);
  }

  // BERPINDAH SOAL DAN MENYIMPAN HASIL
  Future<void> _berikutnya(
    List<OnlineQuestion> soal,
  ) async {
    if (_menyimpan || _jawaban[_nomor] < 0) return;

    if (_nomor < soal.length - 1) {
      setState(() => _nomor++);
      return;
    }

    int benar = 0;

    for (var i = 0; i < soal.length; i++) {
      if (_jawaban[i] == soal[i].correct) {
        benar++;
      }
    }

    final nilai = (benar / soal.length * 100).round();

    setState(() => _menyimpan = true);

    try {
      var tertunda = false;

      await (widget.progressService ?? ProgressService())
          .simpanNilai(
        modulId: widget.modulId,
        nilai: nilai,
        jumlahSoal: soal.length,
      )
          .timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          tertunda = true;
        },
      );

      if (!mounted) return;

      if (tertunda) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Koneksi internet bermasalah. Sambungkan ke internet '
              'agar progres tercatat.',
            ),
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        _jumlahBenar = benar;
        _nilaiAkhir = nilai;
        _selesai = true;
      });
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Gagal menyimpan nilai. Periksa koneksi dan coba lagi.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _menyimpan = false);
      }
    }
  }

  // MENGULANG KUIS
  void _ulangi(int jumlahSoal) {
    setState(() {
      _jawaban
        ..clear()
        ..addAll(List.filled(jumlahSoal, -1));

      _nomor = 0;
      _selesai = false;
      _nilaiAkhir = 0;
      _jumlahBenar = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return UserScaffold(
      body: Column(
        children: [
          const UserBackHeader('Kuis Pembelajaran'),
          Expanded(
            child: FutureBuilder<List<OnlineQuestion>>(
              future: _futureSoal,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const UserStateMessage(
                    icon: Icons.cloud_off_rounded,
                    text: 'Gagal memuat soal. Periksa koneksi dan coba lagi.',
                  );
                }

                if (!snapshot.hasData) {
                  return const UserLoading();
                }

                final soal = snapshot.data!;

                if (soal.isEmpty) {
                  return const UserStateMessage(
                    icon: Icons.quiz_outlined,
                    text:
                        'Soal belum tersedia. Jika sedang offline, sambungkan '
                        'ke internet lalu buka kuis ini lagi.',
                  );
                }

                // INISIALISASI JAWABAN
                if (_jawaban.length != soal.length) {
                  _jawaban
                    ..clear()
                    ..addAll(
                      List.filled(soal.length, -1),
                    );
                }

                if (_selesai) {
                  return _hasilKuis(soal);
                }

                return _tampilanSoal(soal);
              },
            ),
          ),
        ],
      ),
    );
  }

  // TAMPILAN PERTANYAAN
  Widget _tampilanSoal(
    List<OnlineQuestion> soal,
  ) {
    final pertanyaan = soal[_nomor];

    final terakhir = _nomor == soal.length - 1;

    return UserPageBody(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        UserReveal(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.modulTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: UserText.caption(),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pertanyaan ${_nomor + 1} dari ${soal.length}',
                    style: UserText.base(
                      size: 14,
                      weight: FontWeight.w700,
                      color: UserColors.primary,
                    ),
                  ),
                  Text(
                    terakhir ? 'Soal terakhir' : 'Kuis BISINDO',
                    style: UserText.caption(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              UserProgressBar(
                (_nomor + 1) / soal.length,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AnimatedSwitcher(
          duration: userDuration(context, kUserBase),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey(_nomor),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(pertanyaan.text, style: UserText.title()),
                if (pertanyaan.image != null) ...[
                  const SizedBox(height: 16),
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
                        pertanyaan.image!,
                        height: 220,
                        fit: BoxFit.contain,
                        semanticLabel: 'Gambar pertanyaan',
                        errorBuilder: (_, __, ___) => Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Gambar tidak dapat dimuat',
                            textAlign: TextAlign.center,
                            style: UserText.caption(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Text(
                  'Pilih satu jawaban yang paling sesuai.',
                  style: UserText.caption(),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < pertanyaan.options.length; i++) ...[
                  _PilihanJawaban(
                    huruf: String.fromCharCode(65 + i),
                    label: pertanyaan.options[i],
                    selected: _jawaban[_nomor] == i,
                    onTap: () {
                      if (_menyimpan) return;

                      setState(() {
                        _jawaban[_nomor] = i;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        UserPrimaryButton(
          terakhir ? 'Selesaikan Kuis' : 'Berikutnya',
          icon: terakhir ? Icons.check_rounded : Icons.arrow_forward_rounded,
          loading: _menyimpan,
          onTap: _jawaban[_nomor] < 0 || _menyimpan
              ? null
              : () => _berikutnya(soal),
        ),
        if (_nomor > 0) ...[
          const SizedBox(height: 12),
          UserOutlineButton(
            'Soal Sebelumnya',
            icon: Icons.arrow_back_rounded,
            onTap: _menyimpan ? null : () => setState(() => _nomor--),
          ),
        ],
      ],
    );
  }

  // HALAMAN HASIL KUIS
  Widget _hasilKuis(
    List<OnlineQuestion> soal,
  ) {
    return UserPageBody(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        UserReveal(
          index: 0,
          child: Center(
            child: SizedBox(
              width: 168,
              height: 168,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 168,
                    height: 168,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: _nilaiAkhir / 100,
                      ),
                      duration: userDuration(
                        context,
                        const Duration(milliseconds: 900),
                      ),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => CircularProgressIndicator(
                        value: value,
                        strokeWidth: 10,
                        backgroundColor: UserColors.tint,
                        valueColor: const AlwaysStoppedAnimation(
                          UserColors.primary,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$_nilaiAkhir',
                        style: UserText.base(
                          size: 48,
                          weight: FontWeight.w800,
                          color: UserColors.primary,
                          height: 1,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('dari 100', style: UserText.caption()),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        UserReveal(
          index: 1,
          child: Column(
            children: [
              Text('Kuis Selesai!', style: UserText.display()),
              const SizedBox(height: 8),
              Text(
                widget.modulTitle,
                textAlign: TextAlign.center,
                style: UserText.body(size: 14),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        UserReveal(
          index: 2,
          child: Row(
            children: [
              Expanded(
                child: _StatHasil(
                  '$_jumlahBenar',
                  'Benar',
                  Icons.check_circle_outline_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatHasil(
                  '${soal.length - _jumlahBenar}',
                  'Salah',
                  Icons.highlight_off_rounded,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const UserReveal(
          index: 3,
          child: UserNotice(
            icon: Icons.cloud_done_outlined,
            text: 'Nilai terakhir berhasil disimpan '
                'ke Cloud Firestore.',
          ),
        ),
        const SizedBox(height: 24),
        UserReveal(
          index: 4,
          child: Column(
            children: [
              UserPrimaryButton(
                'Ulangi Kuis',
                icon: Icons.replay_rounded,
                onTap: () => _ulangi(soal.length),
              ),
              const SizedBox(height: 12),
              UserOutlineButton(
                'Kembali ke Materi',
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// KARTU PILIHAN JAWABAN
class _PilihanJawaban extends StatelessWidget {
  final String huruf;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PilihanJawaban({
    required this.huruf,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: userDuration(context, kUserFast),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? UserColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(UserRadius.field),
          border: Border.all(
            color: selected ? UserColors.primary : UserColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(UserRadius.field),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: userDuration(context, kUserFast),
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? UserColors.primary : Colors.white,
                      border: Border.all(
                        color:
                            selected ? UserColors.primary : UserColors.border,
                      ),
                    ),
                    child: selected
                        ? const Icon(
                            Icons.check_rounded,
                            size: 18,
                            color: Colors.white,
                          )
                        : Text(
                            huruf,
                            style: UserText.base(
                              size: 13,
                              weight: FontWeight.w700,
                              color: UserColors.body,
                            ),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      label,
                      style: UserText.base(
                        size: 15,
                        weight: selected ? FontWeight.w700 : FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// RINGKASAN NILAI
class _StatHasil extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatHasil(this.value, this.label, this.icon);

  @override
  Widget build(BuildContext context) {
    return UserCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Row(
        children: [
          UserIconBox(icon: icon, size: 40),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: UserText.base(size: 22, weight: FontWeight.w800),
              ),
              Text(label, style: UserText.caption()),
            ],
          ),
        ],
      ),
    );
  }
}
