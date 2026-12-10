import 'package:flutter/foundation.dart';

import '../models/bacaan.dart';
import '../models/manga.dart';
import '../services/database_service.dart';

/// State bersama untuk koleksi bacaan pengguna.
///
/// Dipakai di beberapa halaman sekaligus:
/// - MangaListPage  : badge jumlah koleksi + tanda di kartu (watch/select)
/// - MangaDetailPage: tombol simpan/hapus dari koleksi (watch + read)
/// - KoleksiPage    : daftar isi koleksi (watch + read)
///
/// Data disimpan di SQLite lewat [BacaanRepository], jadi tetap ada setelah
/// aplikasi ditutup. Setiap perubahan memanggil notifyListeners().
class KoleksiProvider extends ChangeNotifier {
  KoleksiProvider({BacaanRepository? repository})
      : _repository = repository ?? DatabaseService();

  final BacaanRepository _repository;

  String? _userId;
  List<Bacaan> _items = [];

  /// Salinan yang tidak bisa diubah dari luar.
  List<Bacaan> get items => List.unmodifiable(_items);

  int get jumlah => _items.length;

  bool ada(String mangaId) => _items.any((b) => b.manga.id == mangaId);

  /// Memuat koleksi milik [userId] dari database.
  /// Dipanggil setelah login (dari MangaListPage).
  Future<void> muat(String userId) async {
    _userId = userId;
    _items = await _repository.ambilSemua(userId);
    notifyListeners();
  }

  /// Dipanggil saat logout supaya koleksi akun lain tidak terlihat.
  void kosongkan() {
    _userId = null;
    _items = [];
    notifyListeners();
  }

  Future<void> tambah(Manga manga) async {
    final userId = _userId;
    if (userId == null || ada(manga.id)) return;

    final tersimpan = await _repository.tambah(Bacaan.baru(manga, userId));
    _items = [tersimpan, ..._items]; // yang terbaru di atas
    notifyListeners();
  }

  Future<void> hapus(String mangaId) async {
    final userId = _userId;
    if (userId == null) return;

    await _repository.hapus(userId, mangaId);
    _items = _items.where((b) => b.manga.id != mangaId).toList();
    notifyListeners();
  }

  /// Dipakai tombol di halaman detail: simpan kalau belum ada,
  /// hapus kalau sudah ada.
  Future<void> toggle(Manga manga) {
    return ada(manga.id) ? hapus(manga.id) : tambah(manga);
  }
}
