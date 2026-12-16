import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'cloud_auth_gate.dart';
import 'data.dart';
import 'screens/dictionary.dart';
import 'screens/home.dart';
import 'screens/modules.dart';
import 'screens/profile.dart';
import 'theme.dart';
import 'user_ui/user_widgets.dart';
import 'widgets.dart';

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

class IsyaratKitaApp extends StatefulWidget {
  const IsyaratKitaApp({super.key});

  @override
  State<IsyaratKitaApp> createState() => _IsyaratKitaAppState();
}

class _IsyaratKitaAppState extends State<IsyaratKitaApp> {
  final _state = AppState();

  @override
  Widget build(BuildContext context) => AppScope(
        state: _state,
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
