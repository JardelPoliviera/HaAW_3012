import 'package:haaw_3012/models/bacaan.dart';
import 'package:haaw_3012/services/database_service.dart';

/// Repository palsu yang menyimpan data di memori (List biasa),
/// dipakai di test supaya tidak membuka database SQLite asli.
class FakeBacaanRepository implements BacaanRepository {
  final List<Bacaan> data = [];
  var _idBerikutnya = 1;

  @override
  Future<List<Bacaan>> ambilSemua(String userId) async =>
      data.where((b) => b.userId == userId).toList();

  @override
  Future<Bacaan> tambah(Bacaan bacaan) async {
    final baru = bacaan.copyWith(id: _idBerikutnya++);
    data.add(baru);
    return baru;
  }

  @override
  Future<void> perbarui(Bacaan bacaan) async {
    final i = data.indexWhere(
      (b) => b.userId == bacaan.userId && b.manga.id == bacaan.manga.id,
    );
    if (i != -1) data[i] = bacaan;
  }

  @override
  Future<void> hapus(String userId, String mangaId) async {
    data.removeWhere((b) => b.userId == userId && b.manga.id == mangaId);
  }
}
