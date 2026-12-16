import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';
import '../viewmodels/modul_list_view_model.dart';

/// Kartu ringkasan progres belajar. Datanya dari [ModulListViewModel].
class FirebaseProgressCard extends StatelessWidget {
  const FirebaseProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ModulListViewModel>();

    if (vm.modulError) {
      return const UserNotice(
        icon: Icons.cloud_off_rounded,
        text: 'Gagal membaca daftar modul.',
        error: true,
      );
    }
    if (!vm.modulLoaded) return const UserLoading(height: 140);

    if (vm.progressError) {
      return const UserNotice(
        icon: Icons.cloud_off_rounded,
        text: 'Gagal membaca progres belajar.',
        error: true,
      );
    }
    if (!vm.progressLoaded) return const UserLoading(height: 140);

    final totalModul = vm.moduls.length;
    final dikerjakan = vm.completedCount;
    final persen = totalModul == 0 ? 0 : (dikerjakan / totalModul * 100).round();
    final nilaiTerakhir = vm.latestScore;

            return UserCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PROGRES BELAJAR',
                              style: UserText.eyebrow(),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$dikerjakan dari $totalModul modul',
                              style: UserText.heading(),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '$persen%',
                        style: UserText.base(
                          size: 34,
                          weight: FontWeight.w800,
                          color: UserColors.primary,
                          height: 1,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  UserProgressBar(
                    totalModul == 0 ? 0 : dikerjakan / totalModul,
                    height: 10,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Progres dihitung berdasarkan kuis yang sudah dikerjakan.',
                    style: UserText.caption(),
                  ),
                  if (nilaiTerakhir != null) ...[
                    const SizedBox(height: 14),
                    const Divider(),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const UserIconBox(
                          icon: Icons.emoji_events_outlined,
                          size: 36,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Nilai kuis terakhir',
                            style: UserText.body(size: 14),
                          ),
                        ),
                        Text(
                          '$nilaiTerakhir/100',
                          style: UserText.base(
                            size: 16,
                            weight: FontWeight.w800,
                            color: UserColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
  }
}
