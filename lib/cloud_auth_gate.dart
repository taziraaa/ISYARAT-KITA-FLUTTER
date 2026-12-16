import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'admin/admin_screens.dart';
import 'admin/admin_theme.dart';
import 'main.dart';
import 'repositories/modul_repository.dart';
import 'repositories/progress_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/login.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/home_view_model.dart';
import 'viewmodels/modul_list_view_model.dart';
import 'viewmodels/profile_view_model.dart';

/// Memilih layar sesuai sesi login dan role akun.
class CloudAuthGate extends StatelessWidget {
  const CloudAuthGate({super.key});

  static Widget _message(String text) => Scaffold(
        body: Center(child: Text(text)),
      );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();

    switch (auth.status) {
      case SessionStatus.checking:
      case SessionStatus.loadingProfile:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      case SessionStatus.authError:
        return _message('Gagal memeriksa sesi login.');
      case SessionStatus.signedOut:
        return const LoginScreen();
      case SessionStatus.profileError:
        return _message('Gagal membaca data akun.');
      case SessionStatus.signedIn:
        break;
    }

    final user = auth.user;

    if (user != null && user.isAdmin) {
      return Theme(
        data: buildAdminTheme(),
        child: const AdminShell(),
      );
    }

    if (user != null && user.isUser) {
      return _UserSession(uid: user.uid);
    }

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Role akun belum terdaftar.'),
            TextButton(
              onPressed: () => auth.signOut(),
              child: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// ViewModel yang terikat pada pengguna yang sedang login. Dibuat di sini,
/// tepat di atas [MainShell], dan dibuang otomatis saat keluar.
class _UserSession extends StatelessWidget {
  const _UserSession({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) => MultiProvider(
        key: ValueKey(uid),
        providers: [
          ChangeNotifierProvider<HomeViewModel>(
            create: (c) => HomeViewModel(
              uid: uid,
              users: c.read<UserRepository>(),
              moduls: c.read<ModulRepository>(),
              progress: c.read<ProgressRepository>(),
            ),
          ),
          ChangeNotifierProvider<ModulListViewModel>(
            create: (c) => ModulListViewModel(
              uid: uid,
              moduls: c.read<ModulRepository>(),
              progress: c.read<ProgressRepository>(),
            ),
          ),
          ChangeNotifierProvider<ProfileViewModel>(
            create: (c) => ProfileViewModel(
              uid: uid,
              users: c.read<UserRepository>(),
            ),
          ),
        ],
        child: const MainShell(),
      );
}
