import 'package:flutter/material.dart';

import 'admin_data.dart';
import 'package:flutter/services.dart';
import 'admin_theme.dart';
import 'screens/account_screen.dart';
import 'widgets/admin_nav_bar.dart';
import 'screens/modul_list_screen.dart';
import 'screens/asset_screen.dart';
import 'screens/dashboard_screen.dart';

// ───────────────────────── Shell ─────────────────────────

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _i = 0;
  static const _nav = <AdminNavItem>[
    AdminNavItem(Icons.dashboard_outlined, 'Dashboard'),
    AdminNavItem(Icons.menu_book_outlined, 'Modul'),
    AdminNavItem(Icons.image_outlined, 'Asset'),
    AdminNavItem(Icons.account_circle_outlined, 'Akun'),
  ];

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: AdminColors.bg,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: AdminColors.bg,
          body: SafeArea(
            bottom: false,
            child: ListenableBuilder(
              listenable: adminStore,
              builder: (_, __) => IndexedStack(
                index: _i,
                children: [
                  DashboardScreen(onGo: (i) => setState(() => _i = i)),
                  const _ModulTab(),
                  const AssetScreen(),
                  const AccountScreen(),
                ],
              ),
            ),
          ),
          bottomNavigationBar: AdminNavBar(
            index: _i,
            items: _nav,
            onChanged: (k) => setState(() => _i = k),
          ),
        ),
      );
}

// ───────────────────────── Kelola Modul ─────────────────────────

class _ModulTab extends StatelessWidget {
  const _ModulTab();

  @override
  Widget build(BuildContext context) => const ModulListScreen();
}
