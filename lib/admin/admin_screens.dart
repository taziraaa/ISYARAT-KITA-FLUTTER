import 'dart:typed_data';

import '../screens/cloud_modules.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../services/modul_detail_service.dart';
import '../services/modul_service.dart';
import '../screens/login.dart';
import '../theme.dart';
import '../widgets.dart';
import 'admin_data.dart';
import '../services/module_media.dart';
import '../asset_video_player.dart';
import '../services/kamus_service.dart';

// ───────────────────────── Helper umum ─────────────────────────

Future<Uint8List?> _pickImage() async {
  final x = await ImagePicker().pickImage(source: ImageSource.gallery);
  return x?.readAsBytes();
}

void _snack(BuildContext c, String m, {bool error = false}) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(
      content: Text(m),
      backgroundColor: error ? AppColors.error : AppColors.ink,
      duration: Duration(seconds: error ? 5 : 3),
    ));

/// Pesan galat di dalam bottom sheet/dialog. Snackbar tidak dipakai di sana
/// karena tertutup oleh sheet.
Widget _errorText(String message) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 18, color: AppColors.error),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: AppText.base(size: 13, color: AppColors.error),
            ),
          ),
        ],
      ),
    );

String? _validasiSoal(Question q) {
  if (q.text.trim().isEmpty) return 'Pertanyaan belum diisi.';
  if (q.text.length > 1000) {
    return 'Pertanyaan terlalu panjang (maksimal 1000 karakter).';
  }
  for (var i = 0; i < q.options.length; i++) {
    final huruf = String.fromCharCode(65 + i);
    final teks = q.options[i].text.trim();
    if (teks.isEmpty) {
      return 'Pilihan jawaban $huruf belum diisi. Keempat pilihan wajib diisi.';
    }
    if (teks.length > 500) {
      return 'Pilihan jawaban $huruf terlalu panjang (maksimal 500 karakter).';
    }
  }
  return null;
}

Future<bool> _confirm(
  BuildContext c,
  String title,
  String msg,
  String yes,
) async {
  final r = await showDialog<bool>(
    context: c,
    barrierColor: kScrim,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppText.base(size: 22, weight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text(msg, style: AppText.bodyText()),
            const SizedBox(height: 22),
            PrimaryButton(yes, onTap: () => Navigator.pop(ctx, true)),
            const SizedBox(height: 12),
            OutlineButtonX('Batal', onTap: () => Navigator.pop(ctx, false)),
          ],
        ),
      ),
    ),
  );
  return r ?? false;
}

/// Kolom teks dengan label, gaya sama seperti AppField tetapi memakai initialValue.
Widget _fld(
  String label,
  String initial,
  ValueChanged<String> onChanged, {
  String hint = '',
  int maxLines = 1,
  String? Function(String?)? validator,
}) {
  OutlineInputBorder b(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: 1.5),
      );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: AppText.label()),
      const SizedBox(height: 8),
      TextFormField(
        initialValue: initial,
        onChanged: onChanged,
        maxLines: maxLines,
        validator: validator,
        autovalidateMode:
            validator == null ? null : AutovalidateMode.onUserInteraction,
        style: AppText.base(color: AppColors.body),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppText.base(color: AppColors.muted),
          filled: true,
          fillColor: AppColors.field,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          enabledBorder: b(AppColors.border),
          focusedBorder: b(AppColors.primary),
          border: b(AppColors.border),
        ),
      ),
    ],
  );
}

class _Pic extends StatelessWidget {
  final Uint8List? bytes;
  final String? asset;
  final bool video;
  final double size;
  const _Pic({this.bytes, this.asset, this.video = false, this.size = 56});

  @override
  Widget build(BuildContext context) {
    Widget icon(IconData i) =>
        Icon(i, color: AppColors.primary, size: size * .45);
    Widget child = icon(Icons.image_outlined);
    if (bytes != null) {
      child = Image.memory(
        bytes!,
        fit: BoxFit.cover,
        width: size,
        height: size,
      );
    } else if (video) {
      child = icon(Icons.play_circle_outline);
    } else if (asset != null) {
      child = Image.asset(
        asset!,
        fit: BoxFit.cover,
        width: size,
        height: size,
        errorBuilder: (_, __, ___) => icon(Icons.broken_image_outlined),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: size,
        height: size,
        color: AppColors.tint,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

Widget _iconBtn(IconData i, VoidCallback f, {Color c = AppColors.primary}) =>
    InkResponse(
      onTap: f,
      radius: 22,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(i, size: 22, color: c),
      ),
    );

Widget _sheet(BuildContext ctx, List<Widget> children) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(ctx).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );

Future<T?> _showSheet<T>(BuildContext c, WidgetBuilder b) =>
    showModalBottomSheet<T>(
      context: c,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      barrierColor: kScrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: b,
    );

const _moduleArt = <String, String>{
  'assets/modules/modul_01_abjad.png': 'Abjad dan ejaan jari',
  'assets/modules/modul_02_sapaan.png': 'Sapaan dan kosakata',
  'assets/modules/modul_03_angka_waktu.png': 'Angka dan waktu',
  'assets/modules/modul_04_keluarga.png': 'Keluarga dan teman',
  'assets/modules/modul_05_percakapan.png': 'Percakapan sederhana',
};

const _moduleVideos = <String, String>{
  'assets/images/J.mp4': 'Video isyarat J',
  'assets/images/R.mp4': 'Video isyarat R',
  'assets/images/Y.mp4': 'Video isyarat Y',
};

Widget _moduleAssetDropdown(
  String label,
  String? value,
  ValueChanged<String?> onChanged, {
  bool includeVideos = false,
}) {
  final availableAssets =
      includeVideos ? {..._moduleArt, ..._moduleVideos} : _moduleArt;
  final selected = availableAssets.containsKey(value) ? value! : '';
  return DropdownButtonFormField<String>(
    initialValue: selected,
    isExpanded: true,
    decoration: InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.field,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    items: [
      const DropdownMenuItem(value: '', child: Text('Tanpa ilustrasi')),
      for (final entry in availableAssets.entries)
        DropdownMenuItem(value: entry.key, child: Text(entry.value)),
    ],
    onChanged: onChanged,
  );
}

// ───────────────────────── Shell ─────────────────────────

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _i = 0;
  static const _nav = <(IconData, String)>[
    (Icons.dashboard_outlined, 'Dashboard'),
    (Icons.photo_library_outlined, 'Asset'),
    (Icons.menu_book_outlined, 'Modul'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: ListenableBuilder(
            listenable: adminStore,
            builder: (_, __) => IndexedStack(
              index: _i,
              children: [
                _Dashboard(onGo: (i) => setState(() => _i = i)),
                const _AssetTab(),
                const _ModulTab(),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 72,
              child: Row(
                children: [
                  for (var k = 0; k < _nav.length; k++)
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _i = k),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 58,
                              height: 32,
                              decoration: BoxDecoration(
                                color: _i == k
                                    ? AppColors.tint
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                _nav[k].$1,
                                size: 24,
                                color: _i == k
                                    ? AppColors.primary
                                    : AppColors.navIcon,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _nav[k].$2,
                              style: AppText.base(
                                size: 12,
                                weight:
                                    _i == k ? FontWeight.w700 : FontWeight.w500,
                                color: _i == k
                                    ? AppColors.primary
                                    : AppColors.navIcon,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
}

// ───────────────────────── Dashboard ─────────────────────────

class _Dashboard extends StatelessWidget {
  final ValueChanged<int> onGo;
  const _Dashboard({required this.onGo});

  Widget _stat(String v, String l) => Expanded(
        child: OutlinedCard(
          radius: 14,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                v,
                style: AppText.base(
                  size: 20,
                  weight: FontWeight.w800,
                  color: AppColors.primary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(l, style: AppText.caption()),
            ],
          ),
        ),
      );

  Widget _menu(IconData i, String t, String s, int tab) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OutlinedCard(
          radius: 14,
          onTap: () => onGo(tab),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(i, color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t,
                        style: AppText.base(size: 16, weight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(s, style: AppText.caption()),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.primary),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = adminStore;
    return PageBody(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [LogoLockup(), PillChip('ADMIN', size: 11, upper: true)],
        ),
        const SizedBox(height: 18),
        Text(
          'Selamat datang, Admin',
          style: AppText.base(color: AppColors.body),
        ),
        const SizedBox(height: 6),
        Text('Dashboard Admin', style: AppText.h2()),
        const SizedBox(height: 18),
        Row(
          children: [
            _stat('${s.assets.length}', 'Asset Kamus'),
            const SizedBox(width: 12),
            _stat('${s.moduls.length}', 'Modul bawaan'),
          ],
        ),
        const SizedBox(height: 22),
        Text('Menu utama', style: AppText.section()),
        const SizedBox(height: 14),
        _menu(
          Icons.photo_library_outlined,
          'Kelola Asset',
          'Gambar gestur untuk halaman Kamus',
          1,
        ),
        _menu(
          Icons.menu_book_outlined,
          'Kelola Modul',
          'Modul, materi, dan kuis BISINDO',
          2,
        ),
        const SizedBox(height: 10),
        OutlinedCard(
          radius: 14,
          onTap: () async {
            if (await _confirm(
                  context,
                  'Keluar dari akun?',
                  'Kamu akan kembali ke halaman Login dan perlu masuk lagi.',
                  'Ya, Keluar',
                ) &&
                context.mounted) {
              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            }
          },
          child: Row(
            children: [
              const Icon(Icons.logout, color: AppColors.error),
              const SizedBox(width: 12),
              Text(
                'Keluar',
                style: AppText.base(
                  size: 16,
                  weight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── Kelola Asset ─────────────────────────

class _AssetTab extends StatefulWidget {
  const _AssetTab();
  @override
  State<_AssetTab> createState() => _AssetTabState();
}

class _AssetTabState extends State<_AssetTab> {
  String _q = '';

  @override
  void initState() {
    super.initState();
    adminStore.addListener(_refresh);
    KamusService.mulai();
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    adminStore.removeListener(_refresh);
    super.dispose();
  }

  void _form({SignAsset? edit}) {
    var key = edit?.key ?? '';
    Uint8List? bytes = edit?.bytes;
    String? error;
    var sedang = false;
    _showSheet(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          return _sheet(ctx, [
            Text(
              edit == null ? 'Tambah Asset' : 'Edit Asset',
              style: AppText.section(),
            ),
            const SizedBox(height: 16),
            _fld(
              'Huruf atau kata',
              key,
              (v) => key = v,
              hint: 'Contoh: A atau Apel',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _Pic(
                  bytes: bytes,
                  asset: edit?.path,
                  video: bytes == null && (edit?.isVideo ?? false),
                  size: 72,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: OutlineButtonX(
                    'Pilih gambar',
                    onTap: () async {
                      final b = await _pickImage();
                      if (b != null) set(() => bytes = b);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (error != null) _errorText(error!),
            PrimaryButton(
              'Simpan',
              onTap: sedang
                  ? null
                  : () async {
                      var nama = key.trim();
                      if (edit != null &&
                          edit.isLetter &&
                          nama.toUpperCase() == edit.key) {
                        nama = edit.key;
                      }
                      final kembar = adminStore.assets.any((a) =>
                          a != edit &&
                          a.key.toLowerCase() == nama.toLowerCase());
                      String? pesan;
                      if (!RegExp(r'^[A-Za-z][A-Za-z0-9 -]{0,39}$')
                          .hasMatch(nama)) {
                        pesan = 'Awali dengan huruf, maksimal 40 karakter.';
                      } else if (edit?.isLetter == true && nama != edit!.key) {
                        pesan = 'Nama huruf tidak bisa diubah.';
                      } else if (kembar) {
                        pesan = 'Asset "$nama" sudah ada.';
                      } else if (edit?.isLetter != true && nama.length < 2) {
                        pesan = 'Kata minimal 2 karakter.';
                      } else if (bytes == null) {
                        pesan = 'Gambar belum dipilih.';
                      }
                      if (pesan != null) {
                        set(() => error = pesan);
                        return;
                      }
                      set(() => sedang = true);
                      try {
                        await KamusService.simpan(nama, bytes!,
                            keyLama: edit?.key);
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) _snack(context, 'Asset "$nama" disimpan.');
                      } catch (e) {
                        if (!ctx.mounted) return;
                        set(() {
                          sedang = false;
                          error = e is FormatException
                              ? e.message
                              : 'Gagal menyimpan: $e';
                        });
                      }
                    },
            ),
          ]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = adminStore.assets
        .where((a) => a.key.toLowerCase().contains(_q.toLowerCase()))
        .toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));
    return PageBody(
      children: [
        const TabTitle('Kelola Asset'),
        Text(
          'Gambar gestur tangan untuk halaman Kamus.',
          style: AppText.bodyText(),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          'Tambah Asset',
          trailing: Icons.add,
          onTap: () => _form(),
        ),
        const SizedBox(height: 14),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.tint,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.tintBorder),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _q = v),
                  style: AppText.base(),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    hintText: 'Cari huruf atau kata...',
                    hintStyle: AppText.base(color: AppColors.body),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('${list.length} asset', style: AppText.caption()),
        const SizedBox(height: 10),
        for (final a in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedCard(
              radius: 14,
              padding: const EdgeInsets.all(12),
              onTap: a.isVideo
                  ? () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text('Video Huruf ${a.key}'),
                          content: SizedBox(
                            width: 400,
                            child: AssetVideoPlayer(assetPath: a.path!),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      );
                    }
                  : null,
              child: Row(
                children: [
                  _Pic(bytes: a.bytes, asset: a.path, video: a.isVideo),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.key,
                          style: AppText.base(
                            size: 17,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${a.isLetter ? 'Huruf' : 'Kata'} • ${a.isVideo ? 'Video' : 'Gambar'}',
                          style: AppText.caption(),
                        ),
                      ],
                    ),
                  ),
                  _iconBtn(Icons.edit_outlined, () => _form(edit: a)),
                  if (!a.isLetter || a.bytes != null)
                    _iconBtn(a.isLetter ? Icons.restore : Icons.delete_outline,
                        () async {
                      if (await _confirm(
                        context,
                        a.isLetter
                            ? 'Kembalikan huruf ${a.key}?'
                            : 'Hapus kata ${a.key}?',
                        a.isLetter
                            ? 'Gambar bawaan akan dipakai lagi.'
                            : 'Kata ini akan hilang dari Kamus.',
                        a.isLetter ? 'Ya, Kembalikan' : 'Ya, Hapus',
                      )) {
                        try {
                          await KamusService.hapus(a.key);
                          if (context.mounted) _snack(context, 'Berhasil.');
                        } catch (e) {
                          if (context.mounted) {
                            _snack(context, 'Gagal: $e', error: true);
                          }
                        }
                      }
                    }, c: AppColors.error),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ───────────────────────── Kelola Modul ─────────────────────────

class _ModulTab extends StatelessWidget {
  const _ModulTab();

  @override
  Widget build(BuildContext context) {
    return const CloudModulesScreen(isAdmin: true);
  }
}

class ModulEditor extends StatefulWidget {
  final int? index;
  final String? modulId;

  const ModulEditor({super.key, this.index, this.modulId});

  @override
  State<ModulEditor> createState() => _ModulEditorState();
}

class _ModulEditorState extends State<ModulEditor> {
  final ModulDetailService detailService = ModulDetailService();

  late Modul d;

  bool _loading = false;
  bool _saving = false;
  String? _loadError;

  String _initialSignature = '';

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
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loadError = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    if (d.title.trim().isEmpty) {
      _snack(context, 'Judul modul wajib diisi.', error: true);
      return;
    }

    // Mode Firestore
    if (widget.modulId != null) {
      setState(() => _saving = true);

      try {
        await detailService.simpanModul(widget.modulId!, d);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Materi dan kuis berhasil disimpan.')),
        );

        Navigator.of(context).pop();
      } catch (e) {
        if (!mounted) return;

        _snack(context, 'Gagal menyimpan: ${pesanError(e)}', error: true);
      } finally {
        if (mounted) {
          setState(() => _saving = false);
        }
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

  Future<Uint8List?> _pickModuleImage(
    BuildContext ctx, {
    ValueChanged<String>? onError,
  }) async {
    try {
      final file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 1000,
          maxHeight: 1000,
          imageQuality: 75);
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      encodeModuleImage(bytes);
      return bytes;
    } catch (e) {
      final pesan = e is FormatException
          ? 'Gambar tidak bisa dipakai: ${e.message}'
          : 'Gagal memilih gambar. Coba pilih gambar lain.';
      if (onError != null) {
        onError(pesan);
      } else if (ctx.mounted) {
        _snack(ctx, pesan, error: true);
      }
      return null;
    }
  }

  Widget _materiCard(Materi m) => Padding(
        key: ObjectKey(m),
        padding: const EdgeInsets.only(bottom: 14),
        child: OutlinedCard(
          radius: 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Materi ${d.materi.indexOf(m) + 1}',
                      style: AppText.eyebrow(color: AppColors.primary),
                    ),
                  ),
                  _iconBtn(
                    Icons.delete_outline,
                    () => setState(() => d.materi.remove(m)),
                    c: AppColors.error,
                  ),
                ],
              ),
              _fld('Judul materi', m.title, (v) => m.title = v),
              const SizedBox(height: 12),
              _fld('Isi materi', m.body, (v) => m.body = v, maxLines: 5),
              const SizedBox(height: 12),
              _moduleAssetDropdown(
                'Media materi',
                m.assetPath,
                (value) => setState(() => m.assetPath = value),
                includeVideos: true,
              ),
              const SizedBox(height: 12),
              _fld(
                'Link YouTube (opsional)',
                m.youtubeUrl ?? '',
                (v) => m.youtubeUrl = v,
                hint: 'https://youtu.be/...',
                validator: (v) {
                  final url = (v ?? '').trim();
                  if (url.isEmpty) return null;
                  return YoutubePlayerController.convertUrlToId(url) == null
                      ? 'Link YouTube tidak valid.'
                      : null;
                },
              ),
              for (final bytes in m.images)
                Row(children: [
                  Expanded(
                      child: Image.memory(bytes,
                          height: 120, fit: BoxFit.contain)),
                  IconButton(
                      tooltip: 'Hapus gambar',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => setState(() => m.images.remove(bytes)))
                ]),
              if (m.images.length < 2)
                TextButton.icon(
                    icon: const Icon(Icons.add_photo_alternate),
                    label: const Text('Tambah gambar materi'),
                    onPressed: () async {
                      final bytes = await _pickModuleImage(context);
                      if (mounted &&
                          bytes != null &&
                          d.materi.contains(m) &&
                          m.images.length < 2)
                        setState(() => m.images.add(bytes));
                    }),
              if (m.assetPath != null && m.assetPath!.isNotEmpty) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: m.assetPath!.toLowerCase().endsWith('.mp4')
                      ? AssetVideoPlayer(assetPath: m.assetPath!)
                      : Image.asset(
                          m.assetPath!,
                          height: 130,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                ),
              ],
            ],
          ),
        ),
      );

  void _questionForm({Question? edit}) {
    final q =
        edit?.copy() ?? Question('', [Option(), Option(), Option(), Option()]);
    String? error;
    _showSheet(
      context,
      (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          return _sheet(ctx, [
            Text(
              edit == null ? 'Tambah Soal' : 'Edit Soal',
              style: AppText.section(),
            ),
            const SizedBox(height: 16),
            _fld('Pertanyaan', q.text, (v) {
              q.text = v;
              if (error != null) set(() => error = null);
            }, maxLines: 2),
            const SizedBox(height: 12),
            if (q.image != null) ...[
              Image.memory(q.image!, height: 140, fit: BoxFit.contain),
              TextButton(
                  onPressed: () => set(() => q.image = null),
                  child: const Text('Hapus gambar soal')),
            ],
            TextButton.icon(
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('Pilih gambar soal'),
                onPressed: () async {
                  final bytes = await _pickModuleImage(
                    ctx,
                    onError: (m) {
                      if (ctx.mounted) set(() => error = m);
                    },
                  );
                  if (ctx.mounted && bytes != null) set(() => q.image = bytes);
                }),
            Text(
              'Gunakan pertanyaan dan empat pilihan jawaban berbentuk teks.',
              style: AppText.caption(),
            ),
            const SizedBox(height: 16),
            Text(
              'Pilihan jawaban (ketuk lingkaran untuk jawaban benar)',
              style: AppText.caption(),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < q.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    _iconBtn(
                      q.correct == i
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      () => set(() => q.correct = i),
                    ),
                    Expanded(
                      child: TextFormField(
                        initialValue: q.options[i].text,
                        onChanged: (v) {
                          q.options[i].text = v;
                          if (error != null) set(() => error = null);
                        },
                        decoration: InputDecoration(
                          hintText: 'Jawaban ${String.fromCharCode(65 + i)}',
                          filled: true,
                          fillColor: AppColors.field,
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            if (error != null) _errorText(error!),
            PrimaryButton(
              'Simpan Soal',
              onTap: () {
                final pesan = _validasiSoal(q);
                if (pesan != null) {
                  set(() => error = pesan);
                  return;
                }
                setState(() {
                  if (edit == null) {
                    d.quiz.add(q);
                  } else {
                    d.quiz[d.quiz.indexOf(edit)] = q;
                  }
                });
                Navigator.pop(ctx);
                if (mounted) {
                  _snack(
                    context,
                    edit == null
                        ? 'Soal ditambahkan ke daftar. Tekan "Simpan Perubahan" agar tersimpan.'
                        : 'Soal diperbarui di daftar. Tekan "Simpan Perubahan" agar tersimpan.',
                  );
                }
              },
            ),
          ]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || _saving) return;
          final aman = _loading || _loadError != null || !_hasUnsavedChanges;
          if (aman ||
              await _confirm(
                context,
                'Keluar tanpa menyimpan?',
                'Perubahan materi atau kuis yang belum disimpan akan hilang.',
                'Ya, Keluar',
              )) {
            if (context.mounted) Navigator.of(context).pop();
          }
        },
        child: _buildBody(context),
      );

  Widget _buildBody(BuildContext context) => _loading
      ? const Scaffold(body: Center(child: CircularProgressIndicator()))
      : _loadError != null
          ? Scaffold(
              appBar: AppBar(title: const Text('Gagal memuat modul')),
              body: Center(child: Text(_loadError!)),
            )
          : DefaultTabController(
              length: 2,
              child: Scaffold(
                backgroundColor: Colors.white,
                body: SafeArea(
                  child: Column(
                    children: [
                      BackHeader(
                        widget.modulId != null || widget.index != null
                            ? 'Edit Modul'
                            : 'Tambah Modul',
                      ),
                      TabBar(
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.body,
                        indicatorColor: AppColors.primary,
                        labelStyle: AppText.base(weight: FontWeight.w700),
                        tabs: const [
                          Tab(text: 'Materi'),
                          Tab(text: 'Kuis'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            PageBody(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 16, 20, 24),
                              children: [
                                Text(
                                  'Perubahan baru tersimpan ke database setelah '
                                  'menekan "Simpan Perubahan".',
                                  style: AppText.caption(),
                                ),
                                const SizedBox(height: 14),
                                _fld(
                                  'Judul modul',
                                  d.title,
                                  (v) => d.title = v,
                                  hint: 'Contoh: Angka & Waktu',
                                ),
                                const SizedBox(height: 14),
                                _moduleAssetDropdown(
                                  'Ilustrasi sampul modul',
                                  d.coverAsset,
                                  (value) =>
                                      setState(() => d.coverAsset = value),
                                ),
                                if (d.coverAsset != null &&
                                    d.coverAsset!.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.asset(
                                      d.coverAsset!,
                                      height: 150,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 20),
                                for (final m in d.materi) _materiCard(m),
                                OutlineButtonX(
                                  'Tambah Materi',
                                  onTap: () => setState(
                                      () => d.materi.add(Materi('', ''))),
                                ),
                                const SizedBox(height: 16),
                                PrimaryButton(
                                  _saving ? 'Menyimpan...' : 'Simpan Perubahan',
                                  onTap: _saving ? null : _save,
                                ),
                              ],
                            ),
                            PageBody(
                              padding:
                                  const EdgeInsets.fromLTRB(20, 16, 20, 24),
                              children: [
                                Text(
                                  'Perubahan baru tersimpan ke database setelah '
                                  'menekan "Simpan Perubahan".',
                                  style: AppText.caption(),
                                ),
                                const SizedBox(height: 14),
                                for (var i = 0; i < d.quiz.length; i++)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: OutlinedCard(
                                      radius: 14,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  'Soal ${i + 1}',
                                                  style: AppText.eyebrow(
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                              _iconBtn(
                                                Icons.edit_outlined,
                                                () => _questionForm(
                                                    edit: d.quiz[i]),
                                              ),
                                              _iconBtn(
                                                Icons.delete_outline,
                                                () => setState(
                                                  () => d.quiz.removeAt(i),
                                                ),
                                                c: AppColors.error,
                                              ),
                                            ],
                                          ),
                                          Text(
                                            d.quiz[i].text,
                                            style: AppText.base(
                                              weight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          for (var k = 0;
                                              k < d.quiz[i].options.length;
                                              k++)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 4,
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    d.quiz[i].correct == k
                                                        ? Icons.check_circle
                                                        : Icons.circle_outlined,
                                                    size: 18,
                                                    color:
                                                        d.quiz[i].correct == k
                                                            ? AppColors.primary
                                                            : AppColors.muted,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      d.quiz[i].options[k].text,
                                                      style: AppText.caption(),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (d.quiz.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: Text(
                                      'Belum ada soal.',
                                      style: AppText.caption(),
                                    ),
                                  ),
                                OutlineButtonX(
                                  'Tambah Soal',
                                  onTap: () => _questionForm(),
                                ),
                                const SizedBox(height: 16),
                                PrimaryButton(
                                  _saving ? 'Menyimpan...' : 'Simpan Perubahan',
                                  onTap: _saving ? null : _save,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
}
