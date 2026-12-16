import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/soal.dart';
import '../repositories/progress_repository.dart';
import '../repositories/quiz_repository.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';
import '../viewmodels/auth_view_model.dart';
import '../viewmodels/load_status.dart';
import '../viewmodels/quiz_view_model.dart';

class CloudQuizScreen extends StatefulWidget {
  final String modulId;
  final String modulTitle;

  const CloudQuizScreen({
    super.key,
    required this.modulId,
    required this.modulTitle,
  });

  @override
  State<CloudQuizScreen> createState() => _CloudQuizScreenState();
}

class _CloudQuizScreenState extends State<CloudQuizScreen> {
  late final QuizViewModel _vm;

  int get _nomor => _vm.nomor;
  bool get _menyimpan => _vm.menyimpan;
  bool get _selesai => _vm.selesai;
  int get _nilaiAkhir => _vm.nilaiAkhir;
  int get _jumlahBenar => _vm.jumlahBenar;

  @override
  void initState() {
    super.initState();
    _vm = QuizViewModel(
      modulId: widget.modulId,
      uid: context.read<AuthViewModel>().uid ?? '',
      quiz: context.read<QuizRepository>(),
      progress: context.read<ProgressRepository>(),
    )
      ..addListener(_onChanged)
      ..load();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _vm
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  // BERPINDAH SOAL DAN MENYIMPAN HASIL
  Future<void> _berikutnya() async {
    final hasil = await _vm.berikutnya();
    if (!mounted) return;

    switch (hasil) {
      case SaveResult.pending:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Koneksi internet bermasalah. Sambungkan ke internet '
              'agar progres tercatat.',
            ),
          ),
        );
      case SaveResult.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Gagal menyimpan nilai. Periksa koneksi dan coba lagi.'),
          ),
        );
      case SaveResult.saved:
      case SaveResult.ignored:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return UserScaffold(
      body: Column(
        children: [
          const UserBackHeader('Kuis Pembelajaran'),
          Expanded(child: _isi()),
        ],
      ),
    );
  }

  Widget _isi() {
    switch (_vm.status) {
      case LoadStatus.error:
        return const UserStateMessage(
          icon: Icons.cloud_off_rounded,
          text: 'Gagal memuat soal. Periksa koneksi dan coba lagi.',
        );
      case LoadStatus.loading:
        return const UserLoading();
      case LoadStatus.empty:
        return const UserStateMessage(
          icon: Icons.quiz_outlined,
          text: 'Soal belum tersedia. Jika sedang offline, sambungkan '
              'ke internet lalu buka kuis ini lagi.',
        );
      case LoadStatus.data:
        return _selesai ? _hasilKuis(_vm.soal) : _tampilanSoal(_vm.soal);
    }
  }

  // TAMPILAN PERTANYAAN
  Widget _tampilanSoal(
    List<Soal> soal,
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
                    selected: _vm.jawabanSaatIni == i,
                    onTap: () => _vm.pilih(i),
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
          onTap: _vm.bisaLanjut ? _berikutnya : null,
        ),
        if (_nomor > 0) ...[
          const SizedBox(height: 12),
          UserOutlineButton(
            'Soal Sebelumnya',
            icon: Icons.arrow_back_rounded,
            onTap: _menyimpan ? null : _vm.sebelumnya,
          ),
        ],
      ],
    );
  }

  // HALAMAN HASIL KUIS
  Widget _hasilKuis(
    List<Soal> soal,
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
            text: 'Nilai terakhir berhasil disimpan ',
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
                onTap: _vm.ulangi,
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
