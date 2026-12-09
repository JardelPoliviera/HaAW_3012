import 'package:flutter/foundation.dart';

import '../models/manga.dart';

/// State bersama untuk koleksi bacaan pengguna.
///
/// Dipakai di beberapa halaman sekaligus:
/// - MangaListPage  : badge jumlah koleksi + tanda di kartu (watch)
/// - MangaDetailPage: tombol simpan/hapus dari koleksi (watch + read)
/// - KoleksiPage    : daftar isi koleksi (watch + read)
///
/// Setiap perubahan memanggil notifyListeners(), sehingga semua widget
/// yang memakai context.watch ikut diperbarui.
class KoleksiProvider extends ChangeNotifier {
  final List<Manga> _items = [];

  /// Salinan yang tidak bisa diubah dari luar, supaya perubahan
  /// hanya lewat method provider (dan selalu memanggil notifyListeners).
  List<Manga> get items => List.unmodifiable(_items);

  int get jumlah => _items.length;

  bool ada(String mangaId) => _items.any((m) => m.id == mangaId);

  void tambah(Manga manga) {
    if (ada(manga.id)) return; // jangan dobel
    _items.insert(0, manga); // yang terbaru di atas
    notifyListeners();
  }

  void hapus(String mangaId) {
    _items.removeWhere((m) => m.id == mangaId);
    notifyListeners();
  }

  /// Dipakai tombol di halaman detail: simpan kalau belum ada,
  /// hapus kalau sudah ada.
  void toggle(Manga manga) {
    if (ada(manga.id)) {
      hapus(manga.id);
    } else {
      tambah(manga);
    }
  }
}
