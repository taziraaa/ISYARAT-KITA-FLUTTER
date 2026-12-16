import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin/admin_screens.dart';
import 'admin/admin_theme.dart';
import 'screens/login.dart';
import 'main.dart';
import 'repositories/user_repository.dart';

class CloudAuthGate extends StatelessWidget {
  const CloudAuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final users = UserRepository();
    return StreamBuilder<User?>(
      stream: users.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authSnapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Gagal memeriksa sesi login.'),
            ),
          );
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: users.watchUser(user.uid),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Scaffold(
                body: Center(
                  child: Text('Gagal membaca data akun.'),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final role = snapshot.data!.data()?['role'];

            if (role == 'admin') {
              return Theme(
                data: buildAdminTheme(),
                child: const AdminShell(),
              );
            }

            if (role == 'user') {
              return const MainShell();
            }

            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Role akun belum terdaftar.'),
                    TextButton(
                      onPressed: () async {
                        await users.signOut();
                      },
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
