import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../cloud_auth_gate.dart';
import '../components/firebase_progress_card.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';

// ───────────────────────── PROFILE ─────────────────────────

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const UserStateMessage(
        icon: Icons.lock_outline_rounded,
        text: 'Silakan login terlebih dahulu.',
      );
    }

    return UserPageBody(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        const UserReveal(index: 0, child: UserTabTitle('Profile')),

        // NAMA USER DARI FIRESTORE
        UserReveal(
          index: 1,
          child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const UserNotice(
                  icon: Icons.cloud_off_rounded,
                  text: 'Gagal memuat nama pengguna.',
                  error: true,
                );
              }

              if (!snapshot.hasData) {
                return const UserLoading(height: 160);
              }

              final nama = snapshot.data?.data()?['name']?.toString() ??
                  'Pengguna IsyaratKita';

              return UserCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    UserAvatar(name: nama, size: 68),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nama,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: UserText.title(),
                          ),
                          const SizedBox(height: 4),
                          // EMAIL DARI FIREBASE AUTHENTICATION
                          Text(
                            user.email ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: UserText.body(size: 14),
                          ),
                          const SizedBox(height: 10),
                          const UserBadge(
                            'PELAJAR BISINDO',
                            icon: Icons.school_outlined,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // PROGRES DARI CLOUD FIRESTORE
        const UserReveal(index: 2, child: FirebaseProgressCard()),

        const SizedBox(height: 16),

        // INFORMASI PROGRES
        const UserReveal(
          index: 3,
          child: UserNotice(
            icon: Icons.trending_up_rounded,
            title: 'Teruskan langkah baikmu',
            text: 'Pantau perkembangan belajarmu melalui '
                'hasil kuis yang tersimpan di akun Firebase.',
          ),
        ),

        const SizedBox(height: 24),

        // MENU PROFIL
        UserReveal(
          index: 4,
          child: UserCard(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Column(
              children: [
                _MenuRow(
                  title: 'Edit Profil',
                  subtitle: 'Informasi akun pengguna',
                  icon: Icons.manage_accounts_outlined,
                  onTap: () {
                    Navigator.of(context).push(
                      userRoute(const EditProfileScreen()),
                    );
                  },
                ),
                const Divider(indent: 16, endIndent: 16),
                _MenuRow(
                  title: 'Keluar',
                  subtitle: 'Akhiri sesi di perangkat ini',
                  icon: Icons.logout_rounded,
                  danger: true,
                  onTap: () => _confirmLogout(context),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        Center(
          child: Text(
            'IsyaratKita • Belajar untuk saling mengerti',
            textAlign: TextAlign.center,
            style: UserText.caption(),
          ),
        ),
      ],
    );
  }
}

// ───────────────────────── MENU ROW ─────────────────────────

class _MenuRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool danger;

  const _MenuRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? UserColors.error : UserColors.primary;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: danger ? UserColors.errorBg : UserColors.tint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, size: 22, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: UserText.base(
                        size: 15,
                        weight: FontWeight.w700,
                        color: danger ? UserColors.error : UserColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: UserText.caption()),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: UserColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── LOGOUT ─────────────────────────

Future<void> _confirmLogout(
  BuildContext context,
) async {
  final konfirmasi = await showUserDialog<bool>(
    context: context,
    builder: (ctx) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const UserIconBox(icon: Icons.logout_rounded, size: 52),
        const SizedBox(height: 18),
        Text('Keluar dari akun?', style: UserText.title()),
        const SizedBox(height: 10),
        Text(
          'Progres belajarmu tetap tersimpan '
          'di Firebase. Kamu perlu login kembali '
          'untuk mengakses aplikasi.',
          style: UserText.body(size: 14),
        ),
        const SizedBox(height: 24),
        UserPrimaryButton(
          'Ya, Keluar',
          onTap: () => Navigator.pop(ctx, true),
        ),
        const SizedBox(height: 12),
        UserOutlineButton(
          'Batal',
          onTap: () => Navigator.pop(ctx, false),
        ),
      ],
    ),
  );

  if (konfirmasi != true || !context.mounted) {
    return;
  }

  try {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.of(
      context,
      rootNavigator: true,
    ).pushAndRemoveUntil(
      userRoute(const CloudAuthGate()),
      (route) => false,
    );
  } catch (e) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal logout: $e'),
      ),
    );
  }
}

// ───────────────────────── EDIT PROFILE ─────────────────────────

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const UserScaffold(
        body: UserStateMessage(
          icon: Icons.lock_outline_rounded,
          text: 'Silakan login kembali.',
        ),
      );
    }

    return UserScaffold(
      body: Column(
        children: [
          const UserBackHeader('Edit Profil'),
          Expanded(
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const UserStateMessage(
                    icon: Icons.cloud_off_rounded,
                    text: 'Gagal membaca informasi akun.',
                  );
                }

                if (!snapshot.hasData) {
                  return const UserLoading();
                }

                final nama = snapshot.data?.data()?['name']?.toString() ??
                    'Pengguna IsyaratKita';

                return UserPageBody(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    UserReveal(
                      index: 0,
                      child: Center(
                        child: UserAvatar(name: nama, size: 88),
                      ),
                    ),
                    const SizedBox(height: 20),
                    UserReveal(
                      index: 1,
                      child: Text(
                        'Informasi akun yang tersimpan '
                        'di Firebase.',
                        textAlign: TextAlign.center,
                        style: UserText.body(size: 14),
                      ),
                    ),
                    const SizedBox(height: 24),
                    UserReveal(
                      index: 2,
                      child: _NamaForm(uid: user.uid, nama: nama),
                    ),
                    const SizedBox(height: 20),
                    UserReveal(
                      index: 3,
                      child: UserReadOnlyField(
                        label: 'Alamat email',
                        value: user.email ?? '',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const UserReveal(
                      index: 4,
                      child: UserNotice(
                        icon: Icons.info_outline_rounded,
                        text: 'Email belum bisa diubah.',
                      ),
                    ),
                    const SizedBox(height: 32),
                    UserOutlineButton(
                      'Kembali ke Profil',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NamaForm extends StatefulWidget {
  final String uid;
  final String nama;
  const _NamaForm({required this.uid, required this.nama});

  @override
  State<_NamaForm> createState() => _NamaFormState();
}

class _NamaFormState extends State<_NamaForm> {
  late final _controller = TextEditingController(text: widget.nama);
  bool _loading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _show(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _simpan() async {
    final nama = _controller.text.trim();
    if (nama.isEmpty || nama.length > 100) {
      _show('Nama harus 1 sampai 100 karakter.');
      return;
    }

    setState(() => _loading = true);
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .update({'name': nama});
      if (mounted) _show('Nama berhasil diperbarui.');
    } on FirebaseException catch (e) {
      if (mounted) _show('Gagal menyimpan nama (${e.code}).');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UserField(
            label: 'Nama lengkap',
            hint: 'Masukkan nama lengkap',
            controller: _controller,
            prefixIcon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!_loading) _simpan();
            },
          ),
          const SizedBox(height: 14),
          UserPrimaryButton(
            _loading ? 'Menyimpan...' : 'Simpan Nama',
            loading: _loading,
            onTap: _loading ? null : _simpan,
          ),
        ],
      );
}
