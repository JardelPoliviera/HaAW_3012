import 'package:flutter/foundation.dart';

import '../models/bacaan.dart';
import '../models/manga.dart';
import '../services/database_service.dart';

// provider koleksi
class KoleksiProvider extends ChangeNotifier {
  KoleksiProvider({BacaanRepository? repository})
    : _repository = repository ?? DatabaseService();

  final BacaanRepository _repository;

  String? _userId;
  List<Bacaan> _items = [];

  List<Bacaan> get items => List.unmodifiable(_items);

  int get jumlah => _items.length;

  bool ada(String mangaId) => _items.any((b) => b.manga.id == mangaId);

  Bacaan? cari(String mangaId) {
    for (final b in _items) {
      if (b.manga.id == mangaId) return b;
    }
    return null;
  }

  // ubah chapter terakhir
  Future<void> ubahChapter(String mangaId, int chapter) async {
    final lama = cari(mangaId);
    if (lama == null) return;

    final total = lama.manga.chapterCount;
    // batasi nilai chapter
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

  // ubah status baca
  Future<void> ubahStatus(String mangaId, String status) async {
    final lama = cari(mangaId);
    if (lama == null) return;
    await _simpanPerubahan(lama.copyWith(statusBaca: status));
  }

  Future<void> _simpanPerubahan(Bacaan baru) async {
    await _repository.perbarui(baru);
    _items = [for (final b in _items) b.manga.id == baru.manga.id ? baru : b];
    notifyListeners();
  }

  // muat koleksi user
  Future<void> muat(String userId) async {
    _userId = userId;
    _items = await _repository.ambilSemua(userId);
    notifyListeners();
  }

  // kosongkan saat logout
  void kosongkan() {
    _userId = null;
    _items = [];
    notifyListeners();
  }

  Future<void> tambah(Manga manga) async {
    final userId = _userId;
    if (userId == null || ada(manga.id)) return;

    final tersimpan = await _repository.tambah(Bacaan.baru(manga, userId));
    _items = [tersimpan, ..._items];
    notifyListeners();
  }

  // batal hapus
  Future<void> kembalikan(Bacaan bacaan) async {
    if (_userId == null || ada(bacaan.manga.id)) return;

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

    // hapus dari list dulu, baru dari database
    _items = _items.where((b) => b.manga.id != mangaId).toList();
    notifyListeners();
    await _repository.hapus(userId, mangaId);
  }

  // simpan / hapus
  Future<void> toggle(Manga manga) {
    return ada(manga.id) ? hapus(manga.id) : tambah(manga);
  }
}
