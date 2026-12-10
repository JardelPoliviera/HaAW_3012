import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/koleksi_provider.dart';
import '../providers/pengaturan_provider.dart';
import '../services/auth_service.dart';

/// Halaman profil dan pengaturan.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.email});

  /// Email pengguna yang diteruskan dari halaman daftar manga.
  final String email;

  Future<void> _keluar(BuildContext context) async {
    // Kosongkan koleksi di memori supaya tidak terlihat oleh akun berikutnya.
    // Datanya tetap aman di SQLite dan dimuat lagi saat login.
    context.read<KoleksiProvider>().kosongkan();
    await AuthService().logout(); // keluar dari Firebase
    if (!context.mounted) return;

    // Tutup semua halaman di atas AuthGate. Karena user sudah null,
    // AuthGate menampilkan halaman login, dan tombol back
    // tidak bisa kembali ke halaman yang butuh login.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<PengaturanProvider>().themeMode;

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
          Text('Tema tampilan', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          // Pilihan disimpan ke shared_preferences lewat PengaturanProvider.
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto),
                label: Text('Sistem'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode),
                label: Text('Terang'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode),
                label: Text('Gelap'),
              ),
            ],
            selected: {themeMode},
            onSelectionChanged: (pilihan) =>
                context.read<PengaturanProvider>().ubahTema(pilihan.first),
          ),
          const SizedBox(height: 24),
          const Divider(),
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
