import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/manga.dart';

// error api
class MangaServiceException implements Exception {
  const MangaServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

// service kitsu api
class MangaService {
  // client bisa diganti saat test
  MangaService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String baseUrl = 'https://kitsu.io/api/edge';
  static const Duration timeout = Duration(seconds: 10);

  // ambil daftar manga populer
  Future<List<Manga>> fetchPopularManga({
    int limit = 20,
    int offset = 0,
    String? jenis,
    String? genre,
  }) async {
    final uri = Uri.parse('$baseUrl/manga').replace(
      queryParameters: {
        'page[limit]': '$limit',
        'page[offset]': '$offset',
        'sort': 'popularityRank',
        // filter opsional
        'filter[subtype]': ?jenis,
        'filter[categories]': ?genre,
      },
    );

    try {
      final response = await _client
          .get(uri, headers: {'Accept': 'application/vnd.api+json'})
          .timeout(timeout);

      if (response.statusCode != 200) {
        throw MangaServiceException(
          'Server sedang bermasalah (kode ${response.statusCode}). Coba lagi nanti.',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'] as List<dynamic>;
      return data
          .map((item) => Manga.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw const MangaServiceException(
        'Koneksi terlalu lama. Periksa internet Anda lalu coba lagi.',
      );
    } on SocketException {
      throw const MangaServiceException(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } on http.ClientException {
      throw const MangaServiceException(
        'Gagal terhubung ke server. Coba lagi nanti.',
      );
    } on FormatException {
      throw const MangaServiceException('Data dari server tidak valid.');
    }
  }
}
