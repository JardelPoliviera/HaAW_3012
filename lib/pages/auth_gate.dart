import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/state_views.dart';
import 'login_page.dart';
import 'manga_list_page.dart';

// cek status login, arahkan ke login atau halaman utama
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.authService});

  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    final service = authService ?? AuthService();

    return StreamBuilder<User?>(
      stream: service.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: LoadingView(pesan: 'Memeriksa sesi login...'),
          );
        }

        final user = snapshot.data;
        if (user == null) return const LoginPage();

        return MangaListPage(userId: user.uid, email: user.email ?? '');
      },
    );
  }
}
