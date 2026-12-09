import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'pages/auth_gate.dart';
import 'providers/koleksi_provider.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  // Wajib sebelum memakai plugin (Firebase) sebelum runApp.
  WidgetsFlutterBinding.ensureInitialized();
  // Konfigurasi dari firebase_options.dart (dibuat oleh flutterfire configure).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const HaAWApp());
}

class HaAWApp extends StatelessWidget {
  const HaAWApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider diletakkan di atas MaterialApp supaya provider
    // bisa dipakai di semua halaman (semua route).
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => KoleksiProvider()),
      ],
      child: MaterialApp(
        title: 'HaAW',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        // AuthGate memilih login atau halaman utama berdasarkan authStateChanges.
        home: const AuthGate(),
      ),
    );
  }
}
