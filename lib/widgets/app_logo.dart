import 'package:flutter/material.dart';

/// Logo HaAW dari aset lokal (assets/images/logo.png).
/// Dipakai ulang di beberapa halaman, misalnya halaman awal dan login.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      semanticLabel: 'Logo HaAW',
    );
  }
}
