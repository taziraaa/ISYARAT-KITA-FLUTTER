import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../cloud_auth_gate.dart';
import '../models/app_exception.dart';
import '../user_ui/user_motion.dart';
import '../user_ui/user_theme.dart';
import '../user_ui/user_widgets.dart';
import '../viewmodels/auth_view_model.dart';
import 'register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _obscure = true;
  bool _error = false;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;

    final email = _email.text.trim();
    final password = _password.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = true);
      return;
    }

    setState(() {
      _loading = true;
      _error = false;
    });

    try {
      await context.read<AuthViewModel>().signIn(email, password);

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        userRoute(const CloudAuthGate()),
        (route) => false,
      );
    } on AppException catch (e) {
      if (!mounted) return;

      if (e.code == 'network-request-failed') {
        _snack('Tidak ada koneksi internet. Coba lagi.');
        return;
      }
      if (e.code == 'too-many-requests') {
        _snack('Terlalu banyak percobaan. Coba lagi beberapa saat lagi.');
        return;
      }

      setState(() => _error = true);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Terjadi kesalahan. Periksa koneksi internet dan coba lagi.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _snack(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _forgotPassword() async {
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _snack('Isi alamat email yang valid di kolom email dulu.');
      return;
    }

    try {
      await context.read<AuthViewModel>().sendPasswordReset(email);
    } on AppException catch (e) {
      if (!mounted) return;
      if (e.code == 'network-request-failed') {
        _snack('Tidak ada koneksi internet. Coba lagi.');
        return;
      }
      // Kode lain sengaja diabaikan agar tidak membocorkan
      // email mana yang terdaftar.
    }

    if (!mounted) return;
    _snack('Jika email terdaftar, tautan reset kata sandi sudah dikirim.');
  }

  @override
  Widget build(BuildContext context) => UserScaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const UserReveal(index: 0, child: UserLogoLockup()),
                  const SizedBox(height: 48),
                  UserReveal(
                    index: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Selamat datang!', style: UserText.display()),
                        const SizedBox(height: 12),
                        Text(
                          'Langkah kecil untuk saling mengerti. Masuk untuk melanjutkan belajar BISINDO.',
                          style: UserText.body(size: 15),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (_error) ...[
                    const UserNotice(
                      icon: Icons.error_outline_rounded,
                      text:
                          'Email atau kata sandi salah. Periksa kembali dan coba lagi.',
                      error: true,
                    ),
                    const SizedBox(height: 20),
                  ],
                  UserReveal(
                    key: const ValueKey('login-form'),
                    index: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        UserField(
                          label: 'Alamat email',
                          hint: 'Masukkan alamat email',
                          controller: _email,
                          error: _error,
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 20),
                        UserField(
                          label: 'Kata sandi',
                          hint: 'Masukkan kata sandi',
                          controller: _password,
                          error: _error,
                          obscure: _obscure,
                          prefixIcon: Icons.lock_outline_rounded,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          suffix: IconButton(
                            tooltip: _obscure
                                ? 'Tampilkan kata sandi'
                                : 'Sembunyikan kata sandi',
                            onPressed: () {
                              setState(() => _obscure = !_obscure);
                            },
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: UserColors.body,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _forgotPassword,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        tapTargetSize: MaterialTapTargetSize.padded,
                      ),
                      child: Text('Lupa kata sandi?', style: UserText.link()),
                    ),
                  ),
                  const SizedBox(height: 8),
                  UserReveal(
                    key: const ValueKey('login-button'),
                    index: 3,
                    child: UserPrimaryButton(
                      _loading ? 'Sedang masuk...' : 'Masuk Sekarang',
                      icon: Icons.arrow_forward_rounded,
                      loading: _loading,
                      onTap: _loading ? null : _submit,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          userRoute(const RegisterScreen()),
                        );
                      },
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Belum punya akun? ',
                              style: UserText.base(
                                size: 15,
                                color: UserColors.body,
                              ),
                            ),
                            TextSpan(
                              text: 'Daftar Gratis',
                              style: UserText.base(
                                size: 15,
                                weight: FontWeight.w700,
                                color: UserColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 18,
                        color: UserColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Progres belajarmu tersimpan di akunmu.',
                          style: UserText.caption(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
