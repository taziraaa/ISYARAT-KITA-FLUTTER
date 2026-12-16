import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/modul_service.dart';
import '../../theme.dart';
import '../../widgets.dart' show LogoLockup;
import '../admin_data.dart';
import '../admin_nav.dart';
import '../admin_theme.dart';
import '../models/modul_row.dart';
import '../services/admin_stats_service.dart';
import '../sheets/migrasi_flow.dart';
import '../sheets/modul_sheet.dart';
import '../widgets/admin_toast.dart';
import '../widgets/hero_stat_card.dart';
import '../widgets/inline_banner.dart';
import '../widgets/quick_action_tile.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onGo;
  const DashboardScreen({super.key, required this.onGo});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = ModulService();
  final _stats = AdminStatsService.instance;

  late Stream<QuerySnapshot<Map<String, dynamic>>> _stream =
      _service.getModuls();
  List<ModulRow>? _rows;

  @override
  Widget build(BuildContext context) =>
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasData) _rows = ModulRow.fromSnapshot(snap.data!);
          return ListenableBuilder(
            listenable: Listenable.merge([_stats, adminStore]),
            builder: (_, __) => _content(snap.hasError),
          );
        },
      );

  Widget _content(bool hasError) {
    final rows = _rows;
    if (rows != null) _stats.ensure(rows.map((r) => r.id));

    int? total, published, materi, soal, noSoal;
    if (rows != null) {
      total = rows.length;
      published = rows.where((r) => r.published).length;
      final counts = [for (final r in rows) _stats.countsOf(r.id)];
      if (counts.every((c) => c != null)) {
        materi = counts.fold<int>(0, (s, c) => s + c!.materi);
        soal = counts.fold<int>(0, (s, c) => s + c!.soal);
        noSoal = counts.where((c) => c!.soal == 0).length;
      }
    }

    final warnVariant = (noSoal == null || total == 0)
        ? StatVariant.normal
        : (noSoal > 0 ? StatVariant.warn : StatVariant.ok);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        _Header(onAvatar: () => widget.onGo(AdminTab.akun)),
        const SizedBox(height: 20),
        if (hasError) ...[
          InlineBanner(
            kind: BannerKind.error,
            icon: Icons.wifi_off,
            title: 'Gagal memuat data',
            message: 'Periksa koneksi internetmu.',
            actionLabel: 'Coba lagi',
            onAction: () => setState(() => _stream = _service.getModuls()),
          ),
          const SizedBox(height: 12),
        ],
        HeroStatCard(
          published: published,
          total: total,
          onReview: () {
            AdminCommands.reviewDrafts();
            widget.onGo(AdminTab.modul);
          },
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.article_outlined,
                  value: materi,
                  label: 'Total materi',
                  onTap: () => widget.onGo(AdminTab.modul),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  icon: Icons.help_outline,
                  value: soal,
                  label: 'Total soal kuis',
                  onTap: () => widget.onGo(AdminTab.modul),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.image_outlined,
                  value: adminStore.assets.length,
                  label: 'Asset kamus',
                  onTap: () => widget.onGo(AdminTab.asset),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  variant: warnVariant,
                  icon: warnVariant == StatVariant.ok
                      ? Icons.check_circle_outline
                      : Icons.warning_amber_rounded,
                  value: total == 0 ? 0 : noSoal,
                  label: warnVariant == StatVariant.ok
                      ? 'Semua modul punya soal'
                      : 'Modul belum ada soal',
                  onTap: () => widget.onGo(AdminTab.modul),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text('Aksi cepat', style: AppText.section()),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: QuickActionTile(
                  icon: Icons.add,
                  label: 'Modul baru',
                  onTap: _newModul,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QuickActionTile(
                  icon: Icons.add_photo_alternate_outlined,
                  label: 'Asset baru',
                  onTap: () {
                    widget.onGo(AdminTab.asset);
                    AdminCommands.newAsset();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: QuickActionTile(
                  icon: Icons.cloud_upload_outlined,
                  label: 'Modul bawaan',
                  onTap: () => MigrasiFlow.run(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _newModul() async {
    final msg = await showModulSheet(context);
    if (msg != null && mounted) AdminToast.show(context, msg);
  }
}

/// Logo, chip ADMIN, avatar, sapaan sesuai jam, dan nama dari akun.
class _Header extends StatelessWidget {
  final VoidCallback onAvatar;
  const _Header({required this.onAvatar});

  static String _greeting(int h) {
    if (h >= 4 && h <= 10) return 'Selamat pagi';
    if (h >= 11 && h <= 14) return 'Selamat siang';
    if (h >= 15 && h <= 17) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: user == null
          ? null
          : FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
      builder: (context, snap) {
        final raw = (snap.data?.data()?['name'] as String?)?.trim();
        final name = (raw == null || raw.isEmpty) ? 'Admin' : raw;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                    child: Align(
                  alignment: Alignment.centerLeft,
                  child: LogoLockup(),
                )),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AdminColors.tint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text('ADMIN',
                      style: AppText.base(
                          size: 11,
                          weight: FontWeight.w700,
                          color: AdminColors.primaryDark,
                          letterSpacing: 0.6)),
                ),
                const SizedBox(width: 4),
                Semantics(
                  button: true,
                  label: 'Buka akun',
                  excludeSemantics: true,
                  onTap: onAvatar,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAvatar,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                              color: AdminColors.tint, shape: BoxShape.circle),
                          child: Text(
                            name.substring(0, 1).toUpperCase(),
                            style: AppText.base(
                                size: 16,
                                weight: FontWeight.w700,
                                color: AdminColors.primary),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('${_greeting(DateTime.now().hour)},',
                style: AppText.base(size: 15, color: AdminColors.inkMuted)),
            const SizedBox(height: 2),
            Semantics(
              header: true,
              child: Text(name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.base(size: 28, weight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }
}
