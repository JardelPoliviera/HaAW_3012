import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haaw_3012/providers/pengaturan_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('tema default adalah sistem jika belum pernah disimpan', () async {
    // Nilai palsu: shared_preferences kosong (tanpa penyimpanan asli).
    SharedPreferences.setMockInitialValues({});

    final pengaturan = PengaturanProvider();
    await pengaturan.muat();

    expect(pengaturan.themeMode, ThemeMode.system);
  });

  test(
    'tema gelap disimpan dan terbaca lagi setelah aplikasi dibuka ulang',
    () async {
      SharedPreferences.setMockInitialValues({});

      await PengaturanProvider().ubahTema(ThemeMode.dark);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(PengaturanProvider.keyTema), 'gelap');

      final dibukaLagi = PengaturanProvider(); // seperti aplikasi dibuka ulang
      await dibukaLagi.muat();
      expect(dibukaLagi.themeMode, ThemeMode.dark);
    },
  );
}
