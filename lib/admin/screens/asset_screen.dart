import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../asset_video_player.dart';
import '../../models/kamus_entry.dart';
import '../../viewmodels/error_messages.dart';
import '../../viewmodels/kamus_view_model.dart';
import '../../theme.dart';
import '../admin_theme.dart';
import '../sheets/asset_sheet.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_search_field.dart';
import '../widgets/admin_tab_header.dart';
import '../widgets/admin_toast.dart';
import '../widgets/asset_card.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/filter_chip_x.dart';
import '../admin_nav.dart';

enum AssetFilter { semua, huruf, kata }

class AssetScreen extends StatefulWidget {
  const AssetScreen({super.key});
  @override
  State<AssetScreen> createState() => _AssetScreenState();
}

class _AssetScreenState extends State<AssetScreen> {
  String _query = '';
  AssetFilter _filter = AssetFilter.semua;
  Key _searchKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    context.read<KamusViewModel>().start();
    AdminCommands.openAssetSheet.addListener(_onOpenSheet);
  }

  @override
  void dispose() {
    AdminCommands.openAssetSheet.removeListener(_onOpenSheet);
    super.dispose();
  }

  /// Permintaan dari Dashboard ("Asset baru").
  void _onOpenSheet() => _openSheet();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => _content(c.maxWidth),
      );

  Widget _content(double width) {
    final all = context.watch<KamusViewModel>().assets;
    final nHuruf = all.where((a) => a.isLetter).length;
    final q = _query.trim().toLowerCase();
    final shown = all.where((a) {
      final okFilter = switch (_filter) {
        AssetFilter.semua => true,
        AssetFilter.huruf => a.isLetter,
        AssetFilter.kata => !a.isLetter,
      };
      return okFilter && (q.isEmpty || a.key.toLowerCase().contains(q));
    }).toList()
      ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));

    // ukuran kartu mengikuti lebar layar dan ukuran font sistem
    final tileW = (width - 40 - 12) / 2;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final extent = tileW + 60 + 40 * scale;
    final cacheW = (tileW * MediaQuery.devicePixelRatioOf(context)).round();

    Widget chip(String label, int n, AssetFilter f) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilterChipX(
            label: label,
            count: n,
            selected: _filter == f,
            onTap: () => setState(() => _filter = f),
          ),
        );

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminTabHeader(
                  eyebrow: 'Kamus',
                  title: 'Asset',
                  subtitle: 'Gambar gestur tangan untuk halaman Kamus.',
                  action: AdminButton(
                    'Asset baru',
                    icon: Icons.add_photo_alternate_outlined,
                    compact: true,
                    onPressed: () => _openSheet(),
                  ),
                ),
                const SizedBox(height: 16),
                AdminSearchField(
                  key: _searchKey,
                  hint: 'Cari huruf atau kata',
                  initial: _query,
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 4),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      chip('Semua', all.length, AssetFilter.semua),
                      chip('Huruf', nHuruf, AssetFilter.huruf),
                      chip('Kata', all.length - nHuruf, AssetFilter.kata),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        if (shown.isEmpty)
          SliverToBoxAdapter(child: _noResult())
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: extent,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final a = shown[i];
                  return AssetCard(
                    key: ValueKey(a.key),
                    asset: a,
                    cacheWidth: cacheW,
                    onOpen: a.isVideo ? () => _preview(a) : null,
                    onEdit: () => _openSheet(a),
                    // kata: hapus · huruf: hanya bila gambarnya sudah diganti
                    onRemove: (!a.isLetter || a.bytes != null)
                        ? () => _remove(a)
                        : null,
                  );
                },
                childCount: shown.length,
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Center(
              child: Text(
                'Menampilkan ${shown.length} dari ${all.length} asset',
                style: AdminText.caption(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _noResult() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        child: Column(
          children: [
            Text(
              _query.trim().isEmpty
                  ? 'Tidak ada asset di filter ini.'
                  : 'Tidak ada asset untuk “${_query.trim()}”',
              textAlign: TextAlign.center,
              style: AppText.bodyText(),
            ),
            TextButton(
              onPressed: () => setState(() {
                _query = '';
                _filter = AssetFilter.semua;
                _searchKey = UniqueKey();
              }),
              child: Text('Hapus filter', style: AppText.link(size: 14)),
            ),
          ],
        ),
      );

  // ───────────── aksi ─────────────

  Future<void> _openSheet([KamusEntry? a]) async {
    final msg = await showAssetSheet(context, edit: a);
    if (msg != null && mounted) AdminToast.show(context, msg);
  }

  Future<void> _remove(KamusEntry a) async {
    final letter = a.isLetter;
    final ok = await ConfirmDialog.show(
      context,
      title: letter ? 'Kembalikan huruf ${a.key}?' : 'Hapus kata ${a.key}?',
      message: letter
          ? 'Gambar bawaan akan dipakai lagi.'
          : 'Kata ini akan hilang dari Kamus.',
      confirmLabel: letter ? 'Ya, kembalikan' : 'Ya, hapus',
      destructive: !letter,
      icon: letter ? Icons.restore : Icons.delete_outline,
    );
    if (!ok || !mounted) return;
    try {
      await context.read<KamusViewModel>().hapus(a.key);
      if (!mounted) return;
      AdminToast.show(
        context,
        letter
            ? 'Huruf ${a.key} dikembalikan ke gambar bawaan.'
            : 'Kata “${a.key}” dihapus.',
      );
    } catch (e) {
      if (mounted) {
        AdminToast.show(context, 'Gagal: ${pesanError(e)}',
            kind: ToastKind.error);
      }
    }
  }

  void _preview(KamusEntry a) => showDialog<void>(
        context: context,
        barrierColor: AdminColors.scrim,
        builder: (ctx) => Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Video huruf ${a.key}', style: AdminText.sheetTitle()),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AssetVideoPlayer(assetPath: a.path!),
                ),
                const SizedBox(height: 16),
                AdminButton('Tutup',
                    outline: true, onPressed: () => Navigator.pop(ctx)),
              ],
            ),
          ),
        ),
      );
}
