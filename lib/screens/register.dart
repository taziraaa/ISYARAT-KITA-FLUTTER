import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _show(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _submit() async {
    if (_loading) return;

    final name = _name.text.trim();
    final email = _email.text.trim().toLowerCase();
    final password = _password.text;

    final emailOk = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    final passOk = password.length >= 6 &&
        RegExp(r'[A-Za-z]').hasMatch(password) &&
        RegExp(r'\d').hasMatch(password);

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _show('Isi semua kolom.');
      return;
    }
    if (!emailOk) {
      _show('Format email tidak valid.');
      return;
    }
    if (!passOk) {
      _show('Kata sandi minimal 6 karakter, berisi huruf dan angka.');
      return;
    }
    if (password != _confirm.text) {
      _show('Konfirmasi kata sandi tidak sama.');
      return;
    }

    setState(() => _loading = true);

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      final user = credential.user!;

      try {
        // Role wajib ada, dibaca oleh CloudAuthGate.
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {
        // Batalkan akun supaya tidak ada akun tanpa profil.
        await user.delete();
        rethrow;
      }

      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _show(switch (e.code) {
        'email-already-in-use' => 'Email sudah terdaftar. Silakan masuk.',
        'invalid-email' => 'Format email tidak valid.',
        'weak-password' => 'Kata sandi terlalu lemah.',
        _ => 'Pendaftaran gagal (${e.code}).',
      });
    } on FirebaseException catch (e) {
      debugPrint('Gagal menyimpan profil: ${e.code}');
      if (!mounted) return;
      _show('Gagal menyimpan profil (${e.code}).');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => UserScaffold(
        body: Column(
          children: [
            const UserBackHeader('Daftar Akun'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        UserReveal(
                          index: 0,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Buat akun baru', style: UserText.display()),
                              const SizedBox(height: 10),
                              Text(
                                'Daftar gratis untuk menyimpan progres belajar BISINDO-mu.',
                                style: UserText.body(size: 14),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        UserReveal(
                          index: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              UserField(
                                label: 'Nama',
                                hint: 'Masukkan nama',
                                controller: _name,
                                prefixIcon: Icons.person_outline_rounded,
                                textInputAction: TextInputAction.next,
                              ),
                              const SizedBox(height: 20),
                              UserField(
                                label: 'Alamat email',
                                hint: 'Masukkan alamat email',
                                controller: _email,
                                prefixIcon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                              ),
                              const SizedBox(height: 20),
                              UserField(
                                label: 'Kata sandi',
                                hint: 'Minimal 6 karakter, huruf dan angka',
                                controller: _password,
                                obscure: _obscure,
                                prefixIcon: Icons.lock_outline_rounded,
                                textInputAction: TextInputAction.next,
                                suffix: IconButton(
                                  tooltip: _obscure
                                      ? 'Tampilkan kata sandi'
                                      : 'Sembunyikan kata sandi',
                                  onPressed: () =>
                                      setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: UserColors.body,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              UserField(
                                label: 'Konfirmasi kata sandi',
                                hint: 'Ketik ulang kata sandi',
                                controller: _confirm,
                                obscure: _obscure,
                                prefixIcon: Icons.lock_outline_rounded,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _submit(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        UserReveal(
                          index: 2,
                          child: UserPrimaryButton(
                            _loading ? 'Sedang mendaftar...' : 'Daftar',
                            loading: _loading,
                            onTap: _loading ? null : _submit,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
