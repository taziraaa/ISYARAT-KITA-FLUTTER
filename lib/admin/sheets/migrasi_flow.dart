import 'package:flutter/material.dart';

import '../../services/migrasi_modul_service.dart';
import '../../services/modul_service.dart' show pesanError;
import '../services/admin_stats_service.dart';
import '../widgets/admin_toast.dart';
import '../widgets/confirm_dialog.dart';

class MigrasiFlow {
  static final running = ValueNotifier<bool>(false);

  static Future<void> run(BuildContext context) async {
    if (running.value) return;
    final ok = await ConfirmDialog.show(
      context,
      title: 'Siapkan modul bawaan?',
      message: 'Lima modul awal beserta materi dan kuis pengantar akan '
          'disiapkan. Data materi atau kuis yang sudah ada tidak akan '
          'ditimpa.',
      confirmLabel: 'Siapkan konten',
      destructive: false,
      icon: Icons.cloud_upload_outlined,
    );
    if (!ok || !context.mounted) return;

    running.value = true;
    try {
      final h = await MigrasiModulService().migrasiModulBawaan();
      AdminStatsService.instance.clear();
      if (context.mounted) {
        AdminToast.show(
          context,
          'Selesai: ${h.modulBaru} modul baru, ${h.materiBaru} materi, '
          '${h.soalBaru} soal ditambahkan. Konten lama tetap dipertahankan.',
        );
      }
    } catch (e) {
      if (context.mounted) {
        AdminToast.show(
          context,
          'Migrasi gagal: ${pesanError(e)}',
          kind: ToastKind.error,
        );
      }
    } finally {
      running.value = false;
    }
  }
}
