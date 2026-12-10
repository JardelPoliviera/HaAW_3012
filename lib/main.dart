import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/auth_gate.dart';
import 'providers/koleksi_provider.dart';
import 'providers/pengaturan_provider.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Wajib sebelum memakai plugin (Firebase, shared_preferences) sebelum runApp.
  WidgetsFlutterBinding.ensureInitialized();
  // Konfigurasi dari firebase_options.dart (dibuat oleh flutterfire configure).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Baca pilihan tema dari shared_preferences sebelum aplikasi tampil.
  final pengaturan = PengaturanProvider();
  await pengaturan.muat();

  runApp(HaAWApp(pengaturan: pengaturan));
}

class HaAWApp extends StatelessWidget {
  const HaAWApp({super.key, required this.pengaturan});

  final PengaturanProvider pengaturan;

  @override
  Widget build(BuildContext context) {
    // MultiProvider diletakkan di atas MaterialApp supaya provider
    // bisa dipakai di semua halaman (semua route).
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KoleksiProvider()),
        // .value karena objeknya sudah dibuat di main().
        ChangeNotifierProvider.value(value: pengaturan),
      ],
      // Consumer: hanya MaterialApp yang dibangun ulang saat tema berubah.
      child: Consumer<PengaturanProvider>(
        builder: (context, pengaturan, _) => MaterialApp(
          title: 'HaAW',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: pengaturan.themeMode,
          // AuthGate memilih login atau halaman utama berdasarkan authStateChanges.
          home: const AuthGate(),
        ),
      ),
    );
  }
}
