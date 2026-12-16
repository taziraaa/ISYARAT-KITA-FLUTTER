import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isyarat_kita/models/app_user.dart';
import 'package:isyarat_kita/models/modul.dart';
import 'package:isyarat_kita/models/progress_entry.dart';
import 'package:isyarat_kita/screens/home.dart';
import 'package:isyarat_kita/screens/modules.dart';
import 'package:isyarat_kita/screens/profile.dart';
import 'package:isyarat_kita/viewmodels/home_view_model.dart';
import 'package:isyarat_kita/viewmodels/modul_list_view_model.dart';
import 'package:isyarat_kita/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeUserRepository users;
  late FakeModulRepository moduls;
  late FakeProgressRepository progress;

  setUp(() {
    users = FakeUserRepository();
    moduls = FakeModulRepository();
    progress = FakeProgressRepository();
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(500, 2000);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(
              uid: 'u1', users: users, moduls: moduls, progress: progress),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ModulListViewModel(uid: 'u1', moduls: moduls, progress: progress),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(uid: 'u1', users: users),
        ),
      ],
      child: MaterialApp(home: Scaffold(body: screen)),
    ));
  }

  testWidgets('ModulesScreen: loading, lalu daftar modul dan progres',
      (tester) async {
    await pumpScreen(tester, const ModulesScreen());
    expect(find.byType(CircularProgressIndicator), findsWidgets);

    moduls.all.add(const [
      Modul(id: 'a', title: 'Abjad', order: 1),
      Modul(id: 'b', title: 'Sapaan', order: 2),
    ]);
    progress.controller
        .add(const [ProgressEntry(modulId: 'a', lastScore: 90)]);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Abjad'), findsOneWidget);
    expect(find.text('Sapaan'), findsOneWidget);
    expect(find.text('1 dari 2 modul'), findsOneWidget);
  });

  testWidgets('ModulesScreen: pesan saat daftar modul kosong atau error',
      (tester) async {
    await pumpScreen(tester, const ModulesScreen());
    moduls.all.add(const []);
    await tester.pump();
    expect(find.textContaining('Belum ada modul'), findsOneWidget);
  });

  testWidgets('ModulesScreen: pesan error saat modul gagal dimuat',
      (tester) async {
    await pumpScreen(tester, const ModulesScreen());
    moduls.all.addError(Exception('x'));
    await tester.pump();
    expect(find.textContaining('belum dapat dimuat'), findsOneWidget);
  });

  testWidgets('HomeScreen: pesan error profil', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    users.controller.addError(Exception('x'));
    await tester.pump();
    expect(find.text('Gagal memuat profil pengguna.'), findsOneWidget);
  });

  testWidgets('ProfileScreen menampilkan nama dan email dari ViewModel',
      (tester) async {
    await pumpScreen(tester, const ProfileScreen());
    users.controller.add(const AppUser(
        uid: 'u1', name: 'Sari Dewi', email: 'sari@mail.com', role: 'user'));
    moduls.all.add(const []);
    progress.controller.add(const []);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Sari Dewi'), findsOneWidget);
    expect(find.text('sari@mail.com'), findsOneWidget);
  });
}
