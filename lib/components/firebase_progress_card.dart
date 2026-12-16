import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/modul_service.dart';

import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';

class FirebaseProgressCard extends StatefulWidget {
  const FirebaseProgressCard({super.key});

  @override
  State<FirebaseProgressCard> createState() => _FirebaseProgressCardState();
}

class _FirebaseProgressCardState extends State<FirebaseProgressCard> {
  final _user = FirebaseAuth.instance.currentUser;

  late final _modulStream =
      FirebaseFirestore.instance.collection('moduls').snapshots();

  late final _progressStream = FirebaseFirestore.instance
      .collection('users')
      .doc(_user!.uid)
      .collection('progress')
      .snapshots();

  @override
  Widget build(BuildContext context) {
    final user = _user;

    if (user == null) {
      return Text(
        'Silakan login terlebih dahulu.',
        style: UserText.body(size: 14),
      );
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _modulStream,
      builder: (context, modulSnapshot) {
        if (modulSnapshot.hasError) {
          return const UserNotice(
            icon: Icons.cloud_off_rounded,
            text: 'Gagal membaca daftar modul.',
            error: true,
          );
        }

        if (!modulSnapshot.hasData) {
          return const UserLoading(height: 140);
        }

        final daftarModul = modulSnapshot.data!.docs
            .where((doc) => ModulService.isPublished(doc.data()))
            .toList();
        final totalModul = daftarModul.length;

        final semuaIdModul = daftarModul.map((doc) => doc.id).toSet();

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _progressStream,
          builder: (context, progressSnapshot) {
            if (progressSnapshot.hasError) {
              return const UserNotice(
                icon: Icons.cloud_off_rounded,
                text: 'Gagal membaca progres belajar.',
                error: true,
              );
            }

            if (!progressSnapshot.hasData) {
              return const UserLoading(height: 140);
            }

            final daftarProgress = progressSnapshot.data!.docs
                .where(
                  (doc) => semuaIdModul.contains(doc.id),
                )
                .where(
                  (doc) => doc.data()['lastScore'] is num,
                )
                .toList();

            final dikerjakan = daftarProgress.length;

            final persen =
                totalModul == 0 ? 0 : (dikerjakan / totalModul * 100).round();

            int? nilaiTerakhir;

            if (daftarProgress.isNotEmpty) {
              daftarProgress.sort((a, b) {
                final aTanggal = a.data()['lastAttemptAt'];
                final bTanggal = b.data()['lastAttemptAt'];

                final aWaktu =
                    aTanggal is Timestamp ? aTanggal.millisecondsSinceEpoch : 0;

                final bWaktu =
                    bTanggal is Timestamp ? bTanggal.millisecondsSinceEpoch : 0;

                return bWaktu.compareTo(aWaktu);
              });

              nilaiTerakhir =
                  (daftarProgress.first.data()['lastScore'] as num).toInt();
            }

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
          },
        );
      },
    );
  }
}
