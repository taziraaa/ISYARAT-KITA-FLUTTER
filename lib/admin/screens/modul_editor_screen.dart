import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/modul_detail_service.dart';
import '../../services/modul_service.dart' show pesanError;
import '../../services/module_media.dart';
import '../../theme.dart';
import '../admin_data.dart';
import '../admin_theme.dart';
import '../sheets/media_picker_sheet.dart';
import '../sheets/soal_sheet.dart';
import '../widgets/admin_back_header.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_field.dart';
import '../widgets/admin_toast.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/illustration_picker.dart';
import '../widgets/inline_banner.dart';
import '../widgets/materi_accordion.dart';
import '../widgets/quiz_card.dart';
import '../widgets/segmented_tabs.dart';
import '../widgets/skeleton_card.dart';
import '../widgets/status_chip.dart';
import '../widgets/sticky_save_bar.dart';

class ModulEditor extends StatefulWidget {
  final int? index;
  final String? modulId;

  const ModulEditor({super.key, this.index, this.modulId});

  @override
  State<ModulEditor> createState() => _ModulEditorState();
}

class _ModulEditorState extends State<ModulEditor> {
  /// Toast diberi jarak agar tidak menutupi bilah simpan.
  static const _toastInset = 92.0;

  final ModulDetailService detailService = ModulDetailService();

  late Modul d;

  bool _loading = false;
  bool _saving = false;
  String? _loadError;
  String _initialSignature = '';
  int _tab = 0;
  int? _openMateri = 0;
  int? _openQuiz = 0;
  String? _titleError;

  bool get _isEdit => widget.modulId != null || widget.index != null;

  /// Ringkasan isi modul, dipakai untuk mendeteksi perubahan yang belum disimpan.
  String _signature(Modul m) => [
        m.title,
        m.coverAsset ?? '',
        for (final x in m.materi)
          '${x.title}|${x.body}|${x.assetPath ?? ''}|${x.youtubeUrl ?? ''}|${x.images.length}',
        for (final q in m.quiz)
          '${q.text}|${q.correct}|${q.image == null ? 0 : 1}|'
              '${q.options.map((o) => o.text).join('\u0001')}',
      ].join('\n');

  bool get _hasUnsavedChanges => _signature(d) != _initialSignature;

  @override
  void initState() {
    super.initState();

    // Mode editor lokal lama
    d = widget.index == null
        ? Modul('')
        : adminStore.moduls[widget.index!].copy();
    _initialSignature = _signature(d);

    // Mode editor online
    if (widget.modulId != null) {
      _loading = true;
      _loadModulOnline();
    }
  }

  Future<void> _loadModulOnline() async {
    try {
      final hasil = await detailService.ambilModul(widget.modulId!);
      if (!mounted) return;
      setState(() {
        d = hasil;
        _initialSignature = _signature(hasil);
        _openMateri = hasil.materi.isEmpty ? null : 0;
        _loadError = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = pesanError(e);
        _loading = false;
      });
    }
  }

  void _toast(String m, {ToastKind kind = ToastKind.error}) =>
      AdminToast.show(context, m, kind: kind, bottomInset: _toastInset);

  Future<void> _save() async {
    if (_saving) return;

    if (d.title.trim().isEmpty) {
      setState(() {
        _tab = 0;
        _titleError = 'Judul modul wajib diisi.';
      });
      _toast('Judul modul wajib diisi.');
      return;
    }

    // Mode Firestore
    if (widget.modulId != null) {
      setState(() => _saving = true);
      try {
        await detailService.simpanModul(widget.modulId!, d);
        if (!mounted) return;
        Navigator.of(context).pop('Materi dan kuis berhasil disimpan.');
      } catch (e) {
        if (!mounted) return;
        _toast('Gagal menyimpan: ${pesanError(e)}');
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
    }

    // Mode lokal lama tetap dipertahankan
    if (widget.index == null) {
      adminStore.moduls.add(d);
    } else {
      adminStore.moduls[widget.index!] = d;
    }
    adminStore.changed();
    if (!mounted) return;
    Navigator.pop(context);
  }

  Future<Uint8List?> _pickModuleImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 75,
      );
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      encodeModuleImage(bytes); // memvalidasi ukuran ≤ 300 KB
      return bytes;
    } catch (e) {
      if (mounted) {
        _toast(e is FormatException
            ? 'Gambar tidak bisa dipakai: ${e.message}'
            : 'Gagal memilih gambar. Coba pilih gambar lain.');
      }
      return null;
    }
  }

  Future<void> _addImage(Materi m) async {
    final bytes = await _pickModuleImage();
    if (!mounted ||
        bytes == null ||
        !d.materi.contains(m) ||
        m.images.length >= 2) {
      return;
    }
    setState(() => m.images.add(bytes));
  }

  Future<void> _pickMedia(Materi m) async {
    final r = await showMediaPickerSheet(context, current: m.assetPath);
    if (r == null || !mounted) return;
    setState(() => m.assetPath = r.isEmpty ? null : r);
  }

  Future<void> _deleteMateri(int i) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus materi ini?',
      message: 'Perubahan baru berlaku setelah Simpan perubahan.',
      confirmLabel: 'Ya, hapus',
    );
    if (!ok || !mounted) return;
    setState(() {
      d.materi.removeAt(i);
      if (_openMateri == i) {
        _openMateri = null;
      } else if (_openMateri != null && _openMateri! > i) {
        _openMateri = _openMateri! - 1;
      }
    });
  }

  Future<void> _questionForm({Question? edit}) async {
    final q = await showSoalSheet(context, edit: edit);
    if (q == null || !mounted) return;
    setState(() {
      if (edit == null) {
        d.quiz.add(q);
        _openQuiz = d.quiz.length - 1;
      } else {
        final i = d.quiz.indexOf(edit);
        if (i >= 0) d.quiz[i] = q;
      }
    });
    _toast(
      edit == null
          ? 'Soal ditambahkan ke daftar. Tekan Simpan perubahan agar tersimpan.'
          : 'Soal diperbarui di daftar. Tekan Simpan perubahan agar tersimpan.',
      kind: ToastKind.info,
    );
  }

  Future<void> _deleteQuestion(int i) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus soal ini?',
      message: 'Perubahan baru berlaku setelah Simpan perubahan.',
      confirmLabel: 'Ya, hapus',
    );
    if (!ok || !mounted) return;
    setState(() {
      d.quiz.removeAt(i);
      if (_openQuiz == i) {
        _openQuiz = null;
      } else if (_openQuiz != null && _openQuiz! > i) {
        _openQuiz = _openQuiz! - 1;
      }
    });
    _toast(
      'Soal dihapus dari daftar. Tekan Simpan perubahan agar tersimpan.',
      kind: ToastKind.info,
    );
  }

  // ───────────── tampilan ─────────────

  @override
  Widget build(BuildContext context) => Theme(
        data: buildAdminTheme(),
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop || _saving) return;
            final aman = _loading || _loadError != null || !_hasUnsavedChanges;
            if (aman ||
                await ConfirmDialog.show(
                  context,
                  title: 'Keluar tanpa menyimpan?',
                  message:
                      'Perubahan materi atau kuis yang belum disimpan akan hilang.',
                  confirmLabel: 'Ya, keluar',
                )) {
              if (context.mounted) Navigator.of(context).pop();
            }
          },
          child: _body(context),
        ),
      );

  Widget _body(BuildContext context) {
    final title = _isEdit ? 'Edit modul' : 'Tambah modul';
    void back() => Navigator.of(context).maybePop();

    if (_loading) {
      return Scaffold(
        backgroundColor: AdminColors.bg,
        body: SafeArea(
          child: Column(
            children: [
              AdminBackHeader(title: title, onBack: back),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    for (var i = 0; i < 3; i++)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: SkeletonCard(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_loadError != null) {
      return Scaffold(
        backgroundColor: AdminColors.bg,
        body: SafeArea(
          child: Column(
            children: [
              AdminBackHeader(title: title, onBack: back),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: InlineBanner(
                  kind: BannerKind.error,
                  title: 'Gagal memuat modul',
                  message: _loadError,
                  actionLabel: 'Coba lagi',
                  onAction: () {
                    setState(() {
                      _loading = true;
                      _loadError = null;
                    });
                    _loadModulOnline();
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AdminColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            AdminBackHeader(
              title: title,
              onBack: back,
              trailing: _hasUnsavedChanges ? const StatusChip.unsaved() : null,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: SegmentedTabs(
                labels: const ['Materi', 'Kuis'],
                counts: [d.materi.length, d.quiz.length],
                index: _tab,
                onChanged: (k) => setState(() => _tab = k),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [_materiTab(), _kuisTab()],
              ),
            ),
            StickySaveBar(
              label: 'Simpan perubahan',
              saving: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _materiTab() => ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AdminColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminField(
                  key: const ValueKey('judul-modul'),
                  label: 'Judul modul',
                  initial: d.title,
                  hint: 'Contoh: Angka dan waktu',
                  maxLength: 100,
                  errorText: _titleError,
                  onChanged: (v) => setState(() {
                    d.title = v;
                    _titleError = null;
                  }),
                ),
                const SizedBox(height: 16),
                IllustrationPicker(
                  value: d.coverAsset,
                  onChanged: (v) => setState(() => d.coverAsset = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (d.materi.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('Belum ada materi.', style: AdminText.caption()),
            ),
          for (var i = 0; i < d.materi.length; i++)
            Padding(
              key: ObjectKey(d.materi[i]),
              padding: const EdgeInsets.only(bottom: 12),
              child: MateriAccordion(
                number: i + 1,
                materi: d.materi[i],
                expanded: _openMateri == i,
                onToggle: () =>
                    setState(() => _openMateri = _openMateri == i ? null : i),
                onDelete: () => _deleteMateri(i),
                onChanged: () => setState(() {}),
                onPickMedia: () => _pickMedia(d.materi[i]),
                onAddImage: () => _addImage(d.materi[i]),
                onRemoveImage: (k) =>
                    setState(() => d.materi[i].images.removeAt(k)),
              ),
            ),
          AdminButton(
            'Tambah materi',
            icon: Icons.add,
            outline: true,
            onPressed: () => setState(() {
              d.materi.add(Materi('', ''));
              _openMateri = d.materi.length - 1;
            }),
          ),
        ],
      );

  Widget _kuisTab() => ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const InlineBanner(
            kind: BannerKind.info,
            message: 'Perubahan tersimpan setelah menekan Simpan perubahan.',
          ),
          const SizedBox(height: 12),
          if (d.quiz.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AdminColors.tint,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.quiz_outlined,
                        color: AdminColors.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada soal. Tambahkan minimal satu agar modul bisa '
                    'dipakai latihan.',
                    textAlign: TextAlign.center,
                    style: AppText.bodyText(),
                  ),
                ],
              ),
            ),
          for (var i = 0; i < d.quiz.length; i++)
            Padding(
              key: ObjectKey(d.quiz[i]),
              padding: const EdgeInsets.only(bottom: 12),
              child: QuizCard(
                number: i + 1,
                question: d.quiz[i],
                expanded: _openQuiz == i,
                onToggle: () =>
                    setState(() => _openQuiz = _openQuiz == i ? null : i),
                onEdit: () => _questionForm(edit: d.quiz[i]),
                onDelete: () => _deleteQuestion(i),
              ),
            ),
          AdminButton(
            'Tambah soal',
            icon: Icons.add,
            outline: true,
            onPressed: () => _questionForm(),
          ),
        ],
      );
}
