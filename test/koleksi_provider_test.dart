import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haaw_3012/models/bacaan.dart';
import 'package:haaw_3012/models/manga.dart';
import 'package:haaw_3012/pages/manga_detail_page.dart';
import 'package:haaw_3012/providers/koleksi_provider.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

const soloLeveling = Manga(
  id: '54114',
  title: 'Solo Leveling',
  synopsis: '',
  subtype: 'manhwa',
  status: 'finished',
  chapterCount: 201,
);

void main() {
  group('KoleksiProvider dengan repository palsu (unit test)', () {
    test('toggle menambah lalu menghapus, dan memberi tahu listener', () async {
      final repo = FakeBacaanRepository();
      final koleksi = KoleksiProvider(repository: repo);
      await koleksi.muat('user-a');

      var jumlahNotifikasi = 0;
      koleksi.addListener(() => jumlahNotifikasi++);

      await koleksi.toggle(soloLeveling);
      expect(koleksi.ada('54114'), isTrue);
      expect(repo.data, hasLength(1)); // ikut tersimpan ke "database"

      await koleksi.toggle(soloLeveling);
      expect(koleksi.ada('54114'), isFalse);
      expect(repo.data, isEmpty);

      expect(jumlahNotifikasi, 2);
    });

    test(
      'koleksi tiap akun terpisah dan dimuat ulang dari repository',
      () async {
        final repo = FakeBacaanRepository();
        final koleksi = KoleksiProvider(repository: repo);

        await koleksi.muat('user-a');
        await koleksi.tambah(soloLeveling);
        await koleksi.tambah(soloLeveling); // tidak boleh dobel
        expect(koleksi.jumlah, 1);

        await koleksi.muat('user-b');
        expect(koleksi.jumlah, 0); // akun lain tidak melihat koleksi user-a

        await koleksi.muat('user-a'); // seperti membuka aplikasi lagi
        expect(koleksi.jumlah, 1);
      },
    );

    test('tracker: chapter dibatasi total dan status ikut berubah', () async {
      final repo = FakeBacaanRepository();
      final koleksi = KoleksiProvider(repository: repo);
      await koleksi.muat('user-a');
      await koleksi.tambah(soloLeveling); // total 201 chapter

      await koleksi.ubahChapter('54114', 10);
      expect(koleksi.cari('54114')!.chapterTerakhir, 10);
      expect(koleksi.cari('54114')!.statusBaca, StatusBaca.sedangDibaca);

      await koleksi.ubahChapter('54114', 999); // melebihi total
      expect(koleksi.cari('54114')!.chapterTerakhir, 201);
      expect(koleksi.cari('54114')!.statusBaca, StatusBaca.selesai);

      // Perubahan juga tersimpan di repository (UPDATE).
      expect(repo.data.single.chapterTerakhir, 201);
    });
  });

  test('Bacaan.toMap lalu fromMap menghasilkan data yang sama', () {
    final asli = Bacaan(
      id: 7,
      userId: 'user-a',
      manga: soloLeveling,
      chapterTerakhir: 42,
      statusBaca: StatusBaca.sedangDibaca,
      ditambahkanPada: DateTime(2026, 12, 11, 10, 30),
    );

    final hasil = Bacaan.fromMap(asli.toMap());

    expect(hasil.id, 7);
    expect(hasil.manga.title, 'Solo Leveling');
    expect(hasil.manga.chapterCount, 201);
    expect(hasil.chapterTerakhir, 42);
    expect(hasil.statusBaca, StatusBaca.sedangDibaca);
    expect(hasil.ditambahkanPada, DateTime(2026, 12, 11, 10, 30));
  });

  testWidgets('tombol di halaman detail menyimpan manga ke koleksi', (
    tester,
  ) async {
    final koleksi = KoleksiProvider(repository: FakeBacaanRepository());
    await koleksi.muat('user-a');

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: koleksi,
        child: const MaterialApp(home: MangaDetailPage(manga: soloLeveling)),
      ),
    );

    await tester.tap(find.text('Simpan ke koleksi'));
    await tester.pumpAndSettle();

    expect(koleksi.ada('54114'), isTrue);
    // Tombol berubah karena halaman memakai context.watch.
    expect(find.text('Hapus dari koleksi'), findsOneWidget);
  });

  testWidgets('tombol + di tracker menaikkan chapter yang tampil', (
    tester,
  ) async {
    final koleksi = KoleksiProvider(repository: FakeBacaanRepository());
    await koleksi.muat('user-a');
    await koleksi.tambah(soloLeveling);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: koleksi,
        child: const MaterialApp(home: MangaDetailPage(manga: soloLeveling)),
      ),
    );
    expect(find.text('Chapter 0 / 201'), findsOneWidget);

    // Gulir dulu sampai tombol terlihat (layar test berukuran kecil).
    await tester.scrollUntilVisible(
      find.byTooltip('Tambah satu chapter'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tambah satu chapter'));
    await tester.pumpAndSettle();

    expect(koleksi.cari('54114')!.chapterTerakhir, 1);
    expect(find.text('Chapter 1 / 201'), findsOneWidget);
    expect(find.text('Sedang dibaca'), findsOneWidget); // status ikut berubah
  });
}
