import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _submit() async {
    if (_loading) return;

    final name = _name.text.trim();
    final email = _email.text.trim();
    final password = _password.text;

    if (name.isEmpty || email.isEmpty || password.length < 6) {
      _show('Isi semua kolom. Kata sandi minimal 6 karakter.');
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
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              const BackHeader('Daftar Akun'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      AppField(
                        label: 'Nama',
                        hint: 'Masukkan nama',
                        controller: _name,
                      ),
                      const SizedBox(height: 22),
                      AppField(
                        label: 'Alamat email',
                        hint: 'Masukkan alamat email',
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 22),
                      AppField(
                        label: 'Kata sandi',
                        hint: 'Minimal 6 karakter',
                        controller: _password,
                        obscure: true,
                      ),
                      const SizedBox(height: 28),
                      PrimaryButton(
                        _loading ? 'Sedang mendaftar...' : 'Daftar',
                        onTap: _loading ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}