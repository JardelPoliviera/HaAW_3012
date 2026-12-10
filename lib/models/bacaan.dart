import 'manga.dart';

/// Satu baris di tabel `bacaan` (SQLite): manga yang disimpan pengguna
/// ke koleksinya, beserta progres bacanya.
class Bacaan {
  const Bacaan({
    this.id,
    required this.userId,
    required this.manga,
    this.chapterTerakhir = 0,
    this.statusBaca = StatusBaca.inginDibaca,
    required this.ditambahkanPada,
  });

  /// Primary key dari SQLite (null sebelum disimpan).
  final int? id;

  /// uid Firebase pemilik koleksi, supaya tiap akun punya koleksi sendiri.
  final String userId;

  final Manga manga;

  /// Chapter terakhir yang sudah dibaca (0 = belum mulai).
  final int chapterTerakhir;

  final String statusBaca;
  final DateTime ditambahkanPada;

  factory Bacaan.baru(Manga manga, String userId) {
    return Bacaan(
      userId: userId,
      manga: manga,
      ditambahkanPada: DateTime.now(),
    );
  }

  /// Membuat salinan dengan beberapa field diganti (objek tetap immutable).
  Bacaan copyWith({int? id, int? chapterTerakhir, String? statusBaca}) {
    return Bacaan(
      id: id ?? this.id,
      userId: userId,
      manga: manga,
      chapterTerakhir: chapterTerakhir ?? this.chapterTerakhir,
      statusBaca: statusBaca ?? this.statusBaca,
      ditambahkanPada: ditambahkanPada,
    );
  }

  /// Objek → Map untuk disimpan ke SQLite (nama key = nama kolom).
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'manga_id': manga.id,
      'judul': manga.title,
      'sinopsis': manga.synopsis,
      'subtype': manga.subtype,
      'status_terbit': manga.status,
      'rating': manga.averageRating,
      'total_chapter': manga.chapterCount,
      'tanggal_mulai': manga.startDate,
      'poster_url': manga.posterUrl,
      'poster_besar_url': manga.posterLargeUrl,
      'chapter_terakhir': chapterTerakhir,
      'status_baca': statusBaca,
      // SQLite tidak punya tipe tanggal, jadi disimpan sebagai teks ISO 8601.
      'ditambahkan_pada': ditambahkanPada.toIso8601String(),
    };
  }

  /// Map dari SQLite → objek.
  factory Bacaan.fromMap(Map<String, Object?> map) {
    return Bacaan(
      id: map['id'] as int?,
      userId: map['user_id'] as String,
      manga: Manga(
        id: map['manga_id'] as String,
        title: map['judul'] as String,
        synopsis: map['sinopsis'] as String? ?? '',
        subtype: map['subtype'] as String? ?? 'manga',
        status: map['status_terbit'] as String? ?? '-',
        averageRating: (map['rating'] as num?)?.toDouble(),
        chapterCount: map['total_chapter'] as int?,
        startDate: map['tanggal_mulai'] as String?,
        posterUrl: map['poster_url'] as String?,
        posterLargeUrl: map['poster_besar_url'] as String?,
      ),
      chapterTerakhir: map['chapter_terakhir'] as int? ?? 0,
      statusBaca: map['status_baca'] as String? ?? StatusBaca.inginDibaca,
      ditambahkanPada: DateTime.parse(map['ditambahkan_pada'] as String),
    );
  }
}

/// Nilai kolom status_baca.
class StatusBaca {
  StatusBaca._();

  static const String inginDibaca = 'ingin_dibaca';
  static const String sedangDibaca = 'sedang_dibaca';
  static const String selesai = 'selesai';

  static const List<String> semua = [inginDibaca, sedangDibaca, selesai];

  static String label(String status) {
    switch (status) {
      case sedangDibaca:
        return 'Sedang dibaca';
      case selesai:
        return 'Selesai';
      default:
        return 'Ingin dibaca';
    }
  }
}
