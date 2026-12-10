/// Satu judul manga/manhwa dari Kitsu API.
///
/// Kitsu memakai format JSON:API, jadi datanya ada di dalam
/// `attributes`, sedangkan `id` ada di luar:
/// { "id": "38", "type": "manga", "attributes": { "canonicalTitle": ... } }
class Manga {
  const Manga({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.subtype,
    required this.status,
    this.averageRating,
    this.chapterCount,
    this.startDate,
    this.posterUrl,
    this.posterLargeUrl,
  });

  final String id;
  final String title;
  final String synopsis;

  /// Jenis bacaan: manga, manhwa, manhua, novel, oneshot, dll.
  final String subtype;

  /// Status terbit: current, finished, tba, unreleased, upcoming.
  final String status;

  /// Rating 0–100. Bisa null kalau belum ada rating.
  final double? averageRating;

  /// Jumlah chapter. Null kalau masih terbit (belum diketahui).
  final int? chapterCount;

  final String? startDate;
  final String? posterUrl;
  final String? posterLargeUrl;

  factory Manga.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'] as Map<String, dynamic>;
    // posterImage bisa null, jadi dicek dulu sebelum dibaca.
    final poster = attributes['posterImage'] as Map<String, dynamic>?;

    return Manga(
      id: json['id'].toString(),
      title: attributes['canonicalTitle'] as String? ?? 'Tanpa judul',
      synopsis: attributes['synopsis'] as String? ?? '',
      subtype: attributes['subtype'] as String? ?? 'manga',
      status: attributes['status'] as String? ?? '-',
      // averageRating dikirim sebagai String, misalnya "84.48".
      averageRating: double.tryParse(
        attributes['averageRating']?.toString() ?? '',
      ),
      chapterCount: attributes['chapterCount'] as int?,
      startDate: attributes['startDate'] as String?,
      posterUrl: poster?['small'] as String?,
      posterLargeUrl: poster?['large'] as String?,
    );
  }

  /// Status terbit dalam Bahasa Indonesia untuk ditampilkan di UI.
  String get statusLabel {
    switch (status) {
      case 'current':
        return 'Masih terbit';
      case 'finished':
        return 'Tamat';
      case 'upcoming':
      case 'unreleased':
        return 'Segera terbit';
      default:
        return 'Belum diketahui';
    }
  }
}
