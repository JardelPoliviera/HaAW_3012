import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/auth_gate.dart';
import 'providers/koleksi_provider.dart';
import 'providers/pengaturan_provider.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // inisialisasi plugin
  WidgetsFlutterBinding.ensureInitialized();
  // koneksi firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // ambil tema tersimpan
  final pengaturan = PengaturanProvider();
  await pengaturan.muat();

  runApp(HaAWApp(pengaturan: pengaturan));
}

class HaAWApp extends StatelessWidget {
  const HaAWApp({super.key, required this.pengaturan});

  final PengaturanProvider pengaturan;

  @override
  Widget build(BuildContext context) {
    // provider untuk semua halaman
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KoleksiProvider()),
        ChangeNotifierProvider.value(value: pengaturan),
      ],
      // tema aplikasi
      child: Consumer<PengaturanProvider>(
        builder: (context, pengaturan, _) => MaterialApp(
          title: 'HaAW',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: pengaturan.themeMode,
          // cek login
          home: const AuthGate(),
        ),
      ),
    );
  }
}
