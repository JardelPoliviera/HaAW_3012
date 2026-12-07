import 'package:flutter/material.dart';

import 'pages/login_page.dart';
import 'theme/app_theme.dart';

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
      home: const LoginPage(),
    );
  }
}
