import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'login_page.dart';

/// Halaman profil dan pengaturan.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.email});

  /// Email pengguna yang diteruskan dari halaman daftar manga.
  final String email;

  Future<void> _keluar(BuildContext context) async {
    await AuthService().logout(); // keluar dari Firebase
    if (!context.mounted) return;

    // pushAndRemoveUntil menghapus semua halaman sebelumnya,
    // jadi setelah logout pengguna tidak bisa kembali dengan tombol back.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 40,
            child: Icon(Icons.person, size: 40),
          ),
          const SizedBox(height: 12),
          Text(
            email,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Keluar'),
            onTap: () => _keluar(context),
          ),
        ],
      ),
    );
  }
}
