import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haaw_3012/pages/manga_list_page.dart';
import 'package:haaw_3012/providers/koleksi_provider.dart';
import 'package:haaw_3012/services/manga_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

/// Membungkus halaman dengan provider, MaterialApp, dan service palsu.
Widget bungkus(MockClient client) {
  return ChangeNotifierProvider(
    create: (_) => KoleksiProvider(repository: FakeBacaanRepository()),
    child: MaterialApp(
      home: MangaListPage(
        userId: 'user-uji',
        email: 'uji@haaw.dev',
        service: MangaService(client: client),
      ),
    ),
  );
}

void main() {
  testWidgets('menampilkan grid judul manga jika data ada', (tester) async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'data': [
            {
              'id': '1',
              'attributes': {
                'canonicalTitle': 'Solo Leveling',
                'subtype': 'manhwa',
                'status': 'finished',
                'posterImage': null,
              },
            },
          ],
        }),
        200,
      ),
    );

    await tester.pumpWidget(bungkus(client));
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Solo Leveling'), findsOneWidget);
  });

  testWidgets('menampilkan pesan kosong jika data kosong', (tester) async {
    final client = MockClient(
      (_) async => http.Response(jsonEncode({'data': []}), 200),
    );

    await tester.pumpWidget(bungkus(client));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada manga untuk ditampilkan.'), findsOneWidget);
  });

  testWidgets('menampilkan error dan tombol coba lagi yang memuat ulang', (
    tester,
  ) async {
    var jumlahPanggilan = 0;
    final client = MockClient((_) async {
      jumlahPanggilan++;
      return http.Response('error', 500);
    });

    await tester.pumpWidget(bungkus(client));
    await tester.pumpAndSettle();

    expect(find.textContaining('Server sedang bermasalah'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(jumlahPanggilan, 2); // API dipanggil ulang
  });

  testWidgets('chip Manhwa memuat ulang data dengan filter jenis', (
    tester,
  ) async {
    final jenisDiminta = <String?>[];
    final client = MockClient((request) async {
      jenisDiminta.add(request.url.queryParameters['filter[subtype]']);
      return http.Response(jsonEncode({'data': []}), 200);
    });

    await tester.pumpWidget(bungkus(client));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Manhwa'));
    await tester.pumpAndSettle();

    // Pertama tanpa filter, lalu dengan filter manhwa.
    expect(jenisDiminta, [null, 'manhwa']);
    expect(find.text('Tidak ada judul untuk filter ini.'), findsOneWidget);
  });

  testWidgets('chip genre digabung dengan filter jenis saat memuat ulang', (
    tester,
  ) async {
    final urlDipanggil = <Uri>[];
    final client = MockClient((request) async {
      urlDipanggil.add(request.url);
      return http.Response(jsonEncode({'data': []}), 200);
    });

    await tester.pumpWidget(bungkus(client));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Manhwa'));
    await tester.pumpAndSettle();
    // Chip genre ada di ListView horizontal: geser dulu sampai terlihat.
    final chipRomansa = find.widgetWithText(ChoiceChip, 'Romansa');
    await tester.scrollUntilVisible(
      chipRomansa,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(chipRomansa);
    await tester.pumpAndSettle();
    await tester.tap(chipRomansa);
    await tester.pumpAndSettle();

    final terakhir = urlDipanggil.last.queryParameters;
    expect(terakhir['filter[subtype]'], 'manhwa');
    expect(terakhir['filter[categories]'], 'romance');

    // Kembali ke "Semua genre": filter genre dihapus, jenis tetap.
    final chipSemua = find.widgetWithText(ChoiceChip, 'Semua genre');
    await tester.scrollUntilVisible(
      chipSemua,
      -150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(chipSemua);
    await tester.pumpAndSettle();
    await tester.tap(chipSemua);
    await tester.pumpAndSettle();
    final akhir = urlDipanggil.last.queryParameters;
    expect(akhir.containsKey('filter[categories]'), isFalse);
    expect(akhir['filter[subtype]'], 'manhwa');
  });
}
