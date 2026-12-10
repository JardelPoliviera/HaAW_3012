import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haaw_3012/models/manga.dart';
import 'package:haaw_3012/pages/koleksi_page.dart';
import 'package:haaw_3012/providers/koleksi_provider.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

void main() {
  testWidgets('swipe-to-delete menghapus item dan "Batal" mengembalikannya', (
    tester,
  ) async {
    final koleksi = KoleksiProvider(repository: FakeBacaanRepository());
    await koleksi.muat('user-a');
    await koleksi.tambah(
      const Manga(
        id: '38',
        title: 'One Piece',
        synopsis: '',
        subtype: 'manga',
        status: 'current',
      ),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: koleksi,
        child: const MaterialApp(home: KoleksiPage()),
      ),
    );
    expect(find.text('One Piece'), findsOneWidget);

    // Geser item ke kiri (gesture swipe).
    await tester.drag(find.text('One Piece'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(koleksi.jumlah, 0);
    expect(find.text('One Piece dihapus dari koleksi'), findsOneWidget);

    // Tekan "Batal" di SnackBar.
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(koleksi.jumlah, 1);
    expect(find.text('One Piece'), findsOneWidget);
  });
}
