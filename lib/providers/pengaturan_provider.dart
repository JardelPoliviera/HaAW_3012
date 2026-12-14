import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// pengaturan tema (shared_preferences)
class PengaturanProvider extends ChangeNotifier {
  // key tema
  static const String keyTema = 'tema';

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  // ambil tema tersimpan
  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = _dariTeks(prefs.getString(keyTema));
    notifyListeners();
  }

  Future<void> ubahTema(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyTema, _keTeks(mode));
  }

  static ThemeMode _dariTeks(String? teks) {
    switch (teks) {
      case 'terang':
        return ThemeMode.light;
      case 'gelap':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _keTeks(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'terang';
      case ThemeMode.dark:
        return 'gelap';
      case ThemeMode.system:
        return 'sistem';
    }
  }
}
