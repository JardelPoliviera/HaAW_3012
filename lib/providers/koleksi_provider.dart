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

  /// Data bacaan untuk satu manga, atau null kalau belum di koleksi.
  Bacaan? cari(String mangaId) {
    for (final b in _items) {
      if (b.manga.id == mangaId) return b;
    }
    return null;
  }

  /// Tracker: menyimpan chapter terakhir yang dibaca.
  /// Status ikut menyesuaikan:
  /// - chapter > 0 dan masih "ingin dibaca" → "sedang dibaca"
  /// - chapter mencapai total chapter       → "selesai"
  Future<void> ubahChapter(String mangaId, int chapter) async {
    final lama = cari(mangaId);
    if (lama == null) return;

    final total = lama.manga.chapterCount;
    // Batasi: tidak boleh negatif dan tidak boleh melebihi total (kalau diketahui).
    var chapterBaru = chapter < 0 ? 0 : chapter;
    if (total != null && chapterBaru > total) chapterBaru = total;

    var status = lama.statusBaca;
    if (total != null && chapterBaru >= total) {
      status = StatusBaca.selesai;
    } else if (chapterBaru > 0 && status != StatusBaca.sedangDibaca) {
      status = StatusBaca.sedangDibaca;
    }

    await _simpanPerubahan(
      lama.copyWith(chapterTerakhir: chapterBaru, statusBaca: status),
    );
  }

  /// Tracker: mengubah status baca secara manual.
  Future<void> ubahStatus(String mangaId, String status) async {
    final lama = cari(mangaId);
    if (lama == null) return;
    await _simpanPerubahan(lama.copyWith(statusBaca: status));
  }

  Future<void> _simpanPerubahan(Bacaan baru) async {
    await _repository.perbarui(baru); // UPDATE di SQLite
    _items = [for (final b in _items) b.manga.id == baru.manga.id ? baru : b];
    notifyListeners();
  }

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

  /// Mengembalikan bacaan yang baru dihapus (tombol "Batal" di SnackBar),
  /// lengkap dengan progres chapter dan statusnya.
  Future<void> kembalikan(Bacaan bacaan) async {
    if (_userId == null || ada(bacaan.manga.id)) return;

    // Dibuat ulang tanpa id supaya SQLite memberi id baru.
    final tanpaId = Bacaan(
      userId: bacaan.userId,
      manga: bacaan.manga,
      chapterTerakhir: bacaan.chapterTerakhir,
      statusBaca: bacaan.statusBaca,
      ditambahkanPada: bacaan.ditambahkanPada,
    );
    final tersimpan = await _repository.tambah(tanpaId);
    _items = [..._items, tersimpan]
      ..sort((a, b) => b.ditambahkanPada.compareTo(a.ditambahkanPada));
    notifyListeners();
  }

  Future<void> hapus(String mangaId) async {
    final userId = _userId;
    if (userId == null) return;

    // Daftar di memori diperbarui dulu (langsung, tanpa menunggu database),
    // karena Dismissible mewajibkan item hilang dari list saat itu juga.
    _items = _items.where((b) => b.manga.id != mangaId).toList();
    notifyListeners();
    await _repository.hapus(userId, mangaId); // DELETE di SQLite
  }

  /// Dipakai tombol di halaman detail: simpan kalau belum ada,
  /// hapus kalau sudah ada.
  Future<void> toggle(Manga manga) {
    return ada(manga.id) ? hapus(manga.id) : tambah(manga);
  }
}
