import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/state_views.dart';
import 'login_page.dart';
import 'manga_list_page.dart';

/// Penjaga pintu aplikasi. Mendengarkan authStateChanges():
/// - masih menunggu Firebase  → layar loading
/// - ada user (sudah login)   → halaman daftar manga
/// - tidak ada user           → halaman login
///
/// Karena itu halaman utama hanya bisa dibuka setelah login,
/// dan aplikasi langsung masuk kalau sesi login masih tersimpan.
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

        // uid dan email dikirim ke halaman utama lewat constructor.
        return MangaListPage(userId: user.uid, email: user.email ?? '');
      },
    );
  }
}
