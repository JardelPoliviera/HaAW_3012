/// Satu genre untuk filter. [slug] adalah nama kategori di Kitsu API
/// (dikirim sebagai filter[categories]), [label] yang tampil di layar.
class Genre {
  const Genre(this.slug, this.label);

  final String slug;
  final String label;
}

/// Daftar genre yang ditampilkan sebagai chip filter.
/// Dipilih dari kategori Kitsu yang paling banyak judulnya;
/// kategori khusus dewasa sengaja tidak dimasukkan.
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
