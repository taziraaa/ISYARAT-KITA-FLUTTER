import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../admin_nav.dart';
import '../../services/modul_service.dart';
import '../../theme.dart';
import 'modul_editor_screen.dart';
import '../admin_theme.dart';
import '../models/modul_row.dart';
import '../services/admin_stats_service.dart';
import '../sheets/action_sheet.dart';
import '../sheets/modul_sheet.dart';
import '../sheets/migrasi_flow.dart';
import '../widgets/admin_button.dart';
import '../widgets/admin_search_field.dart';
import '../widgets/admin_tab_header.dart';
import '../widgets/admin_toast.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/filter_chip_x.dart';
import '../widgets/inline_banner.dart';
import '../widgets/module_card.dart';
import '../widgets/skeleton_card.dart';

class ModulListScreen extends StatefulWidget {
  const ModulListScreen({super.key});
  @override
  State<ModulListScreen> createState() => _ModulListScreenState();
}

class _ModulListScreenState extends State<ModulListScreen> {
  final _service = ModulService();
  final _stats = AdminStatsService.instance;

  late Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
      _service.getModuls();
  List<ModulRow>? _rows;
  String _query = '';
  ModulFilter _filter = ModulFilter.semua;
  Key _searchKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    AdminCommands.modulFilter.addListener(_applyCommand);
  }

  @override
  void dispose() {
    AdminCommands.modulFilter.removeListener(_applyCommand);
    super.dispose();
  }

  /// Permintaan dari Dashboard (mis. "Tinjau draft").
  void _applyCommand() {
    final f = AdminCommands.modulFilter.value;
    if (f == null) return;
    AdminCommands.modulFilter.value = null;
    setState(() {
      _filter = f;
      _query = '';
      _searchKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasData) _rows = ModulRow.fromSnapshot(snap.data!);
          return ListenableBuilder(
            listenable: _stats,
            builder: (_, __) => _content(snap.hasError),
          );
        },
      );

  Widget _content(bool hasError) {
    final rows = _rows;
    if (rows != null) _stats.ensure(rows.map((r) => r.id));
    final kids = <Widget>[
      AdminTabHeader(
        eyebrow: 'Konten',
        title: 'Modul',
        action: AdminButton('Modul baru',
            icon: Icons.add, compact: true, onPressed: () => _openSheet()),
      ),
      const SizedBox(height: 16),
    ];
    if (hasError) {
      kids.addAll([
        InlineBanner(
          kind: BannerKind.error,
          icon: Icons.wifi_off,
          title: 'Gagal memuat modul',
          message: 'Periksa koneksi internetmu.',
          actionLabel: 'Coba lagi',
          onAction: () => setState(() => _stream = _service.getModuls()),
        ),
        const SizedBox(height: 12),
      ]);
    }
    if (rows == null) {
      if (!hasError) {
        kids.addAll([
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: SkeletonCard(),
            ),
        ]);
      }
    } else if (rows.isEmpty) {
      kids.add(_empty());
    } else {
      kids.addAll(_items(rows));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: kids,
    );
  }

  List<Widget> _items(List<ModulRow> rows) {
    final nTerbit = rows.where((r) => r.published).length;
    final q = _query.trim().toLowerCase();
    final shown = rows.where((r) {
      final okFilter = switch (_filter) {
        ModulFilter.semua => true,
        ModulFilter.terbit => r.published,
        ModulFilter.draft => !r.published,
      };
      return okFilter && (q.isEmpty || r.title.toLowerCase().contains(q));
    }).toList();
    final missingBuiltin = rows.length < 5 ||
        [for (var i = 1; i <= 5; i++) 'modul-0$i']
            .any((id) => !rows.any((r) => r.id == id));

    Widget chip(String label, int n, ModulFilter f) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilterChipX(
            label: label,
            count: n,
            selected: _filter == f,
            onTap: () => setState(() => _filter = f),
          ),
        );

    return [
      AdminSearchField(
        key: _searchKey,
        hint: 'Cari judul modul',
        initial: _query,
        onChanged: (v) => setState(() => _query = v),
      ),
      const SizedBox(height: 4),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            chip('Semua', rows.length, ModulFilter.semua),
            chip('Terbit', nTerbit, ModulFilter.terbit),
            chip('Draft', rows.length - nTerbit, ModulFilter.draft),
          ],
        ),
      ),
      const SizedBox(height: 8),
      if (shown.isEmpty)
        _noResult()
      else
        for (final r in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ModuleCard(
              key: ValueKey(r.id),
              title: r.title,
              coverAsset: r.coverAsset,
              published: r.published,
              materi: _stats.countsOf(r.id)?.materi,
              soal: _stats.countsOf(r.id)?.soal,
              onTap: () => _openEditor(r),
              onMenu: () => _menu(r),
              onToggle: (next) => _setPublished(r, next),
            ),
          ),
      if (missingBuiltin) Center(child: _migrasiLink()),
    ];
  }

  Widget _noResult() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Text(
              _query.trim().isEmpty
                  ? 'Tidak ada modul di filter ini.'
                  : 'Tidak ada modul bernama “${_query.trim()}”',
              textAlign: TextAlign.center,
              style: AppText.bodyText(),
            ),
            TextButton(
              onPressed: () => setState(() {
                _query = '';
                _filter = ModulFilter.semua;
                _searchKey = UniqueKey();
              }),
              child: Text('Hapus filter', style: AppText.link(size: 14)),
            ),
          ],
        ),
      );

  Widget _empty() => Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AdminColors.tint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.menu_book_outlined,
                  size: 32, color: AdminColors.primary),
            ),
            const SizedBox(height: 16),
            Text('Mulai modul pertamamu', style: AdminText.sheetTitle()),
            const SizedBox(height: 6),
            Text(
              'Buat modul baru atau siapkan 5 modul bawaan.',
              textAlign: TextAlign.center,
              style: AppText.bodyText(),
            ),
            const SizedBox(height: 20),
            AdminButton('Buat modul',
                icon: Icons.add, compact: true, onPressed: () => _openSheet()),
            const SizedBox(height: 8),
            _migrasiLink(),
          ],
        ),
      );

  Widget _migrasiLink() => ValueListenableBuilder<bool>(
        valueListenable: MigrasiFlow.running,
        builder: (context, busy, _) => TextButton.icon(
          onPressed: busy ? null : () => MigrasiFlow.run(context),
          icon: busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.cloud_upload_outlined, size: 20),
          label: Text(
            busy ? 'Menyiapkan konten…' : 'Siapkan 5 modul bawaan',
            style: AppText.link(size: 14),
          ),
        ),
      );

  // ───────────── aksi ─────────────

  Future<void> _openSheet([ModulRow? r]) async {
    final c = r == null ? null : _stats.countsOf(r.id);
    final msg = await showModulSheet(
      context,
      id: r?.id,
      title: r?.title ?? '',
      description: r?.description ?? '',
      coverAsset: r?.coverAsset,
      published: r?.published ?? false,
      materi: c?.materi ?? 0,
      soal: c?.soal ?? 0,
    );
    if (msg != null && mounted) AdminToast.show(context, msg);
  }

  Future<void> _openEditor(ModulRow r) async {
    final msg = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ModulEditor(modulId: r.id)),
    );
    if (!mounted) return;
    _stats.refresh(r.id);
    if (msg != null) AdminToast.show(context, msg);
  }

  Future<void> _menu(ModulRow r) async {
    final a = await showModulActionSheet(
      context,
      title: r.title,
      published: r.published,
    );
    if (a == null || !mounted) return;
    switch (a) {
      case ModulAction.togglePublish:
        await _setPublished(r, !r.published);
      case ModulAction.editInfo:
        await _openSheet(r);
      case ModulAction.editContent:
        await _openEditor(r);
      case ModulAction.delete:
        await _delete(r);
    }
  }

  Future<void> _setPublished(ModulRow r, bool next) async {
    if (next) {
      final c = _stats.countsOf(r.id) ?? await _stats.load(r.id);
      if (!mounted) return;
      if (c != null && c.soal == 0) {
        final ok = await ConfirmDialog.show(
          context,
          title: 'Belum ada soal kuis',
          message: 'Modul tanpa soal akan tampil kosong di bagian kuis user. '
              'Tetap terbitkan?',
          confirmLabel: 'Ya, terbitkan',
          destructive: false,
          icon: Icons.warning_amber_rounded,
        );
        if (!ok) return;
      }
    }
    try {
      await _service.ubahPublikasi(id: r.id, published: next);
      if (!mounted) return;
      AdminToast.show(
        context,
        next
            ? 'Modul diterbitkan. User sudah bisa melihatnya.'
            : 'Modul dijadikan draft dan disembunyikan dari user.',
      );
    } catch (e) {
      if (!mounted) return;
      AdminToast.show(
        context,
        'Gagal mengubah status: ${pesanError(e)}',
        kind: ToastKind.error,
      );
    }
  }

  Future<void> _delete(ModulRow r) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Hapus modul ini?',
      message: 'Semua materi dan soal di dalamnya ikut terhapus dan tidak '
          'bisa dikembalikan.',
      confirmLabel: 'Ya, hapus',
    );
    if (!ok || !mounted) return;
    try {
      await _service.hapusModul(r.id);
      _stats.forget(r.id);
      if (mounted) AdminToast.show(context, 'Modul berhasil dihapus.');
    } catch (e) {
      if (mounted) {
        AdminToast.show(
          context,
          'Gagal menghapus: ${pesanError(e)}',
          kind: ToastKind.error,
        );
      }
    }
  }
}
