// model genre
class Genre {
  const Genre(this.slug, this.label);

  final String slug;
  final String label;
}

// daftar genre untuk filter
const List<Genre> daftarGenre = [
  Genre('action', 'Aksi'),
  Genre('adventure', 'Petualangan'),
  Genre('comedy', 'Komedi'),
  Genre('drama', 'Drama'),
  Genre('fantasy', 'Fantasi'),
  Genre('romance', 'Romansa'),
  Genre('school-life', 'Kehidupan Sekolah'),
  Genre('slice-of-life', 'Slice of Life'),
  Genre('science-fiction', 'Fiksi Ilmiah'),
  Genre('mystery', 'Misteri'),
  Genre('supernatural', 'Supernatural'),
  Genre('sports', 'Olahraga'),
  Genre('historical', 'Sejarah'),
];
