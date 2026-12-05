import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'widgets/app_logo.dart';

void main() {
  runApp(const HaAWApp());
}

class HaAWApp extends StatelessWidget {
  const HaAWApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HaAW',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const WelcomePage(),
    );
  }
}

/// Halaman sementara untuk menampilkan logo, font, dan tema.
/// Nanti diganti halaman login setelah navigasi dibuat.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppLogo(size: 140),
              const SizedBox(height: 24),
              Text(
                'Selamat datang di HaAW',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Katalog dan tracker bacaan manga & manhwa',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
