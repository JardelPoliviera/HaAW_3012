import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:haaw_3012/models/manga.dart';
import 'package:haaw_3012/services/manga_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Contoh satu item dari respons Kitsu API (dipotong seperlunya).
final Map<String, dynamic> contohJson = {
  'id': '54114',
  'type': 'manga',
  'attributes': {
    'canonicalTitle': 'Solo Leveling',
    'synopsis': 'Sinopsis singkat.',
    'subtype': 'manhwa',
    'status': 'finished',
    'averageRating': '84.48',
    'chapterCount': 201,
    'startDate': '2018-03-04',
    'posterImage': {
      'small': 'https://media.kitsu.app/small.jpg',
      'large': 'https://media.kitsu.app/large.jpg',
    },
  },
};

void main() {
  group('Manga.fromJson (unit test)', () {
    test('membaca semua field dari JSON Kitsu', () {
      final manga = Manga.fromJson(contohJson);

      expect(manga.id, '54114');
      expect(manga.title, 'Solo Leveling');
      expect(manga.subtype, 'manhwa');
      expect(manga.averageRating, 84.48);
      expect(manga.chapterCount, 201);
      expect(manga.posterUrl, 'https://media.kitsu.app/small.jpg');
      expect(manga.statusLabel, 'Tamat');
    });

    test('tetap aman jika rating, chapter, dan poster kosong', () {
      final manga = Manga.fromJson({
        'id': 38,
        'attributes': {
          'canonicalTitle': 'One Piece',
          'status': 'current',
          'averageRating': null,
          'chapterCount': null,
          'posterImage': null,
        },
      });

      expect(manga.id, '38');
      expect(manga.averageRating, isNull);
      expect(manga.chapterCount, isNull);
      expect(manga.posterUrl, isNull);
      expect(manga.statusLabel, 'Masih terbit');
    });
  });

  group('MangaService dengan MockClient (tanpa jaringan asli)', () {
    test('mengembalikan daftar manga jika status 200', () async {
      final client = MockClient((request) async {
        expect(request.url.queryParameters['sort'], 'popularityRank');
        return http.Response(
          jsonEncode({
            'data': [contohJson],
          }),
          200,
        );
      });

      final hasil = await MangaService(client: client).fetchPopularManga();

      expect(hasil, hasLength(1));
      expect(hasil.first.title, 'Solo Leveling');
    });

    test(
      'filter jenis dikirim sebagai filter[subtype] hanya jika dipilih',
      () async {
        final urlDipanggil = <Uri>[];
        final client = MockClient((request) async {
          urlDipanggil.add(request.url);
          return http.Response(jsonEncode({'data': []}), 200);
        });
        final service = MangaService(client: client);

        await service.fetchPopularManga(jenis: 'manhwa');
        await service.fetchPopularManga(); // tanpa filter

        expect(urlDipanggil[0].queryParameters['filter[subtype]'], 'manhwa');
        expect(
          urlDipanggil[1].queryParameters.containsKey('filter[subtype]'),
          isFalse,
        );
      },
    );

    test('melempar MangaServiceException jika status bukan 200', () async {
      final client = MockClient((_) async => http.Response('error', 500));

      expect(
        () => MangaService(client: client).fetchPopularManga(),
        throwsA(isA<MangaServiceException>()),
      );
    });
  });
}
