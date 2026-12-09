import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haaw_3012/models/manga.dart';
import 'package:haaw_3012/pages/manga_detail_page.dart';
import 'package:haaw_3012/providers/koleksi_provider.dart';
import 'package:provider/provider.dart';

const soloLeveling = Manga(
  id: '54114',
  title: 'Solo Leveling',
  synopsis: '',
  subtype: 'manhwa',
  status: 'finished',
);

void main() {
  group('KoleksiProvider (unit test)', () {
    test('toggle menambah lalu menghapus, dan memberi tahu listener', () {
      final koleksi = KoleksiProvider();
      var jumlahNotifikasi = 0;
      koleksi.addListener(() => jumlahNotifikasi++);

      koleksi.toggle(soloLeveling);
      expect(koleksi.ada('54114'), isTrue);
      expect(koleksi.jumlah, 1);

      koleksi.toggle(soloLeveling);
      expect(koleksi.ada('54114'), isFalse);
      expect(koleksi.jumlah, 0);

      expect(jumlahNotifikasi, 2);
    });

    test('tambah tidak membuat data dobel', () {
      final koleksi = KoleksiProvider()
        ..tambah(soloLeveling)
        ..tambah(soloLeveling);

      expect(koleksi.jumlah, 1);
    });
  });

  testWidgets('tombol di halaman detail menyimpan manga ke koleksi',
      (tester) async {
    final koleksi = KoleksiProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: koleksi,
        child: const MaterialApp(home: MangaDetailPage(manga: soloLeveling)),
      ),
    );

    await tester.tap(find.text('Simpan ke koleksi'));
    await tester.pump();

    expect(koleksi.ada('54114'), isTrue);
    // Tombol berubah karena halaman memakai context.watch.
    expect(find.text('Hapus dari koleksi'), findsOneWidget);
  });
}
