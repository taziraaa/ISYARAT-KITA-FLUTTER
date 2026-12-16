import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../services/modul_service.dart' show pesanError;
import '../../theme.dart';
import '../admin_theme.dart';
import '../widgets/admin_tab_header.dart';
import '../widgets/admin_toast.dart';
import '../widgets/confirm_dialog.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  Future<void> _logout() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Keluar dari akun?',
      message: 'Kamu akan kembali ke halaman Login dan perlu masuk lagi.',
      confirmLabel: 'Ya, keluar',
      icon: Icons.logout,
    );
    if (!ok || !mounted) return;
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      if (mounted) {
        AdminToast.show(context, 'Gagal keluar: ${pesanError(e)}',
            kind: ToastKind.error);
      }
    }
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
        final email = user?.email ?? '-';
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const AdminTabHeader(eyebrow: 'Pengaturan', title: 'Akun'),
            const SizedBox(height: 20),
            _card(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                        color: AdminColors.tint, shape: BoxShape.circle),
                    child: Text(
                      name.substring(0, 1).toUpperCase(),
                      style: AppText.base(
                          size: 32,
                          weight: FontWeight.w600,
                          color: AdminColors.primary),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(name,
                      textAlign: TextAlign.center,
                      style: AppText.base(size: 20, weight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(email, style: AdminText.caption()),
                  const SizedBox(height: 12),
                  Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AdminColors.tint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.shield_outlined,
                            size: 14, color: AdminColors.primaryDark),
                        const SizedBox(width: 6),
                        Text('Administrator',
                            style: AppText.base(
                                size: 12,
                                weight: FontWeight.w700,
                                color: AdminColors.primaryDark)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _card(
              child: Column(
                children: [
                  _row(Icons.mail_outline, 'Email', email),
                  const Divider(height: 1, color: AdminColors.border),
                  _row(Icons.person_outline, 'Peran', 'Admin'),
                  const Divider(height: 1, color: AdminColors.border),
                  FutureBuilder<PackageInfo>(
                    future: _info,
                    builder: (_, s) => _row(
                      Icons.info_outline,
                      'Versi aplikasi',
                      s.hasData
                          ? '${s.data!.version} (${s.data!.buildNumber})'
                          : '—',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AdminColors.dangerStrong,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _logout,
                icon: const Icon(Icons.logout),
                label: Text('Keluar', style: AppText.button()),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 16),
  }) =>
      Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AdminColors.border),
        ),
        child: child,
      );

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AdminColors.tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: AdminColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AdminText.caption()),
                  const SizedBox(height: 2),
                  Text(value,
                      style: AppText.base(size: 15, weight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      );
}
