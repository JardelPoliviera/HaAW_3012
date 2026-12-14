// model manga dari kitsu api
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

  final String subtype;

  final String status;

  final double? averageRating;

  final int? chapterCount;

  final String? startDate;
  final String? posterUrl;
  final String? posterLargeUrl;

  factory Manga.fromJson(Map<String, dynamic> json) {
    final attributes = json['attributes'] as Map<String, dynamic>;
    // poster bisa kosong
    final poster = attributes['posterImage'] as Map<String, dynamic>?;

    return Manga(
      id: json['id'].toString(),
      title: attributes['canonicalTitle'] as String? ?? 'Tanpa judul',
      synopsis: attributes['synopsis'] as String? ?? '',
      subtype: attributes['subtype'] as String? ?? 'manga',
      status: attributes['status'] as String? ?? '-',
      // rating dikirim dalam bentuk string
      averageRating: double.tryParse(
        attributes['averageRating']?.toString() ?? '',
      ),
      chapterCount: attributes['chapterCount'] as int?,
      startDate: attributes['startDate'] as String?,
      posterUrl: poster?['small'] as String?,
      posterLargeUrl: poster?['large'] as String?,
    );
  }

  // status terbit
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
