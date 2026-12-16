import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'cloud_auth_gate.dart';
import 'package:provider/provider.dart';
import 'repositories/admin_modul_repository.dart';
import 'repositories/admin_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/kamus_repository.dart';
import 'repositories/modul_repository.dart';
import 'repositories/progress_repository.dart';
import 'repositories/quiz_repository.dart';
import 'repositories/user_repository.dart';
import 'viewmodels/admin/admin_modul_view_model.dart';
import 'viewmodels/admin/admin_stats_view_model.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/kamus_view_model.dart';
import 'screens/dictionary.dart';
import 'screens/home.dart';
import 'screens/modules.dart';
import 'screens/profile.dart';
import 'theme.dart';
import 'user_ui/user_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const IsyaratKitaApp());
}

/// Akar aplikasi. Semua repository dibuat sekali di sini (bisa diganti fake
/// pada tes) dan dibagikan lewat Provider.
class IsyaratKitaApp extends StatefulWidget {
  const IsyaratKitaApp({
    super.key,
    this.auth,
    this.users,
    this.moduls,
    this.quiz,
    this.progress,
    this.kamus,
    this.adminModul,
    this.admin,
  });

  final AuthRepository? auth;
  final UserRepository? users;
  final ModulRepository? moduls;
  final QuizRepository? quiz;
  final ProgressRepository? progress;
  final KamusRepository? kamus;
  final AdminModulRepository? adminModul;
  final AdminRepository? admin;

  @override
  State<IsyaratKitaApp> createState() => _IsyaratKitaAppState();
}

class _IsyaratKitaAppState extends State<IsyaratKitaApp> {
  late final AuthRepository _auth = widget.auth ?? FirebaseAuthRepository();
  late final UserRepository _users = widget.users ?? FirestoreUserRepository();
  late final ModulRepository _moduls =
      widget.moduls ?? FirestoreModulRepository();
  late final QuizRepository _quiz = widget.quiz ?? FirestoreQuizRepository();
  late final ProgressRepository _progress =
      widget.progress ?? FirestoreProgressRepository();
  late final KamusRepository _kamus =
      widget.kamus ?? FirestoreKamusRepository();
  late final AdminModulRepository _adminModul =
      widget.adminModul ?? FirestoreAdminModulRepository();
  late final AdminRepository _admin =
      widget.admin ?? FirestoreAdminRepository();

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          Provider<AuthRepository>.value(value: _auth),
          Provider<UserRepository>.value(value: _users),
          Provider<ModulRepository>.value(value: _moduls),
          Provider<QuizRepository>.value(value: _quiz),
          Provider<ProgressRepository>.value(value: _progress),
          Provider<KamusRepository>.value(value: _kamus),
          Provider<AdminModulRepository>.value(value: _adminModul),
          Provider<AdminRepository>.value(value: _admin),
          ChangeNotifierProvider<AuthViewModel>(
            create: (_) => AuthViewModel(auth: _auth, users: _users),
          ),
          ChangeNotifierProvider<KamusViewModel>(
            create: (_) => KamusViewModel(_kamus),
          ),
          ChangeNotifierProvider<AdminStatsViewModel>(
            create: (_) => AdminStatsViewModel(_admin),
          ),
          ChangeNotifierProvider<AdminModulViewModel>(
            create: (_) => AdminModulViewModel(
              moduls: _moduls,
              admin: _adminModul,
              tools: _admin,
            ),
          ),
        ],
        child: MaterialApp(
          title: 'IsyaratKita',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          home: const CloudAuthGate(),
        ),
      );
}

/// Bottom navigation shell: Beranda · Modul · Kamus · Profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  /// Lets child screens (e.g. "Lihat semua") switch tabs.
  static void goToTab(BuildContext context, int i) =>
      context.findAncestorStateOfType<_MainShellState>()?._select(i);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  /// Tab dibangun saat pertama kali dibuka, sehingga animasi masuk setiap
  /// halaman terlihat ketika pengguna membukanya. Setelah itu state tab
  /// dipertahankan oleh IndexedStack.
  final Set<int> _dikunjungi = {0};

  static const _screens = <Widget>[
    HomeScreen(),
    ModulesScreen(),
    DictionaryScreen(),
    ProfileScreen(),
  ];

  void _select(int i) => setState(() {
        _index = i;
        _dikunjungi.add(i);
      });

  @override
  Widget build(BuildContext context) => UserScaffold(
        body: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _screens.length; i++)
              _dikunjungi.contains(i) ? _screens[i] : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: UserBottomNav(index: _index, onTap: _select),
      );
}
