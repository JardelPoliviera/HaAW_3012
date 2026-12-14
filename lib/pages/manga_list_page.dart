import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/genre.dart';
import '../models/manga.dart';
import '../providers/koleksi_provider.dart';
import '../services/manga_service.dart';
import '../widgets/manga_card.dart';
import '../widgets/state_views.dart';
import 'koleksi_page.dart';
import 'manga_detail_page.dart';
import 'profile_page.dart';

/// Halaman utama: grid manga terpopuler dari Kitsu API.
class MangaListPage extends StatefulWidget {
  const MangaListPage({
    super.key,
    required this.userId,
    required this.email,
    this.service,
  });

  /// uid dan email pengguna, diterima dari AuthGate lewat constructor.
  final String userId;
  final String email;

  /// Boleh diisi service palsu saat widget test. Kalau null,
  /// dipakai MangaService asli.
  final MangaService? service;

  @override
  State<MangaListPage> createState() => _MangaListPageState();
}

class _MangaListPageState extends State<MangaListPage> {
  late final MangaService _service;

  // Tiga variabel ini menentukan keadaan yang tampil di layar.
  bool _sedangMemuat = true;
  String? _pesanError;
  List<Manga> _daftar = [];

  /// Filter jenis yang sedang dipilih: null (semua), 'manga', atau 'manhwa'.
  String? _jenis;

  /// Slug genre yang sedang dipilih, null berarti semua genre.
  String? _genre;

  /// Nomor permintaan terakhir. Kalau pengguna cepat berganti filter,
  /// jawaban API yang datang terlambat (milik filter lama) diabaikan.
  int _nomorPermintaan = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? MangaService();
    // Dipanggil sekali di initState, bukan di build,
    // supaya API tidak dipanggil ulang setiap kali build.
    _muatManga();
    // Muat koleksi milik user ini dari SQLite. Pakai read (bukan watch)
    // karena di initState kita hanya memanggil aksi.
    context.read<KoleksiProvider>().muat(widget.userId);
  }

  /// Mengambil data dari API. Dipakai saat halaman dibuka,
  /// saat tombol "Coba lagi" ditekan, dan saat pull-to-refresh.
  /// Saat pull-to-refresh, grid tetap tampil (indikator dari RefreshIndicator),
  /// jadi tidak perlu berganti ke layar loading penuh.
  Future<void> _muatManga({bool dariRefresh = false}) async {
    final nomor = ++_nomorPermintaan;
    setState(() {
      if (!dariRefresh) _sedangMemuat = true;
      _pesanError = null;
    });

    try {
      final hasil = await _service.fetchPopularManga(
        jenis: _jenis,
        genre: _genre,
      );
      // Abaikan kalau halaman sudah ditutup atau sudah ada permintaan baru.
      if (!mounted || nomor != _nomorPermintaan) return;
      setState(() => _daftar = hasil);
    } on MangaServiceException catch (e) {
      if (!mounted || nomor != _nomorPermintaan) return;
      setState(() => _pesanError = e.message);
    } finally {
      if (mounted && nomor == _nomorPermintaan) {
        setState(() => _sedangMemuat = false);
      }
    }
  }

  /// Dipanggil saat chip jenis ditekan: simpan pilihan lalu muat ulang.
  void _pilihJenis(String? jenis) {
    if (jenis == _jenis) return;
    setState(() => _jenis = jenis);
    _muatManga();
  }

  /// Dipanggil saat chip genre ditekan: simpan pilihan lalu muat ulang.
  void _pilihGenre(String? genre) {
    if (genre == _genre) return;
    setState(() => _genre = genre);
    _muatManga();
  }

  void _bukaDetail(Manga manga) {
    // Objek manga dikirim ke halaman detail lewat constructor.
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => MangaDetailPage(manga: manga)));
  }

  /// Gesture long press pada kartu: simpan/hapus dari koleksi
  /// tanpa membuka halaman detail.
  Future<void> _simpanCepat(Manga manga) async {
    final koleksi = context.read<KoleksiProvider>();
    final sudahAda = koleksi.ada(manga.id);
    await koleksi.toggle(manga);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            sudahAda
                ? '${manga.title} dihapus dari koleksi'
                : '${manga.title} disimpan ke koleksi',
          ),
        ),
      );
  }

  void _bukaProfil() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ProfilePage(email: widget.email)));
  }

  void _bukaKoleksi() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const KoleksiPage()));
  }

  @override
  Widget build(BuildContext context) {
    // watch: angka badge ikut berubah saat koleksi bertambah/berkurang.
    final jumlahKoleksi = context.watch<KoleksiProvider>().jumlah;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HaAW'),
        actions: [
          IconButton(
            tooltip: 'Koleksi',
            onPressed: _bukaKoleksi,
            icon: Badge(
              isLabelVisible: jumlahKoleksi > 0,
              label: Text('$jumlahKoleksi'),
              child: const Icon(Icons.bookmarks_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.person_outline),
            onPressed: _bukaProfil,
          ),
        ],
      ),
      // Baris filter selalu tampil di atas, isi di bawahnya mengikuti
      // empat keadaan data.
      body: Column(
        children: [
          _buildFilterJenis(),
          _buildFilterGenre(),
          Expanded(child: _buildIsi()),
        ],
      ),
    );
  }

  /// Chip filter jenis: Semua · Manga · Manhwa.
  Widget _buildFilterJenis() {
    const pilihan = <String?, String>{
      null: 'Semua',
      'manga': 'Manga',
      'manhwa': 'Manhwa',
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Wrap(
        spacing: 8,
        children: [
          for (final entry in pilihan.entries)
            ChoiceChip(
              label: Text(entry.value),
              selected: _jenis == entry.key,
              onSelected: (_) => _pilihJenis(entry.key),
            ),
        ],
      ),
    );
  }

  /// Chip filter genre dalam satu baris yang bisa digeser ke samping.
  /// ListView.builder horizontal: chip dibuat hanya saat terlihat.
  Widget _buildFilterGenre() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        // +1 untuk chip "Semua genre" di posisi pertama.
        itemCount: daftarGenre.length + 1,
        itemBuilder: (context, index) {
          final genre = index == 0 ? null : daftarGenre[index - 1];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(genre?.label ?? 'Semua genre'),
              selected: _genre == genre?.slug,
              onSelected: (_) => _pilihGenre(genre?.slug),
            ),
          );
        },
      ),
    );
  }

  /// Memilih tampilan sesuai empat keadaan data.
  Widget _buildIsi() {
    // 1. Loading
    if (_sedangMemuat) {
      return const LoadingView(pesan: 'Memuat daftar manga...');
    }

    // 2. Error + tombol coba lagi
    if (_pesanError != null) {
      return ErrorView(pesan: _pesanError!, onRetry: _muatManga);
    }

    // 3. Kosong
    if (_daftar.isEmpty) {
      return EmptyView(
        pesan: _jenis == null && _genre == null
            ? 'Belum ada manga untuk ditampilkan.'
            : 'Tidak ada judul untuk filter ini.',
      );
    }

    // 4. Data. RefreshIndicator = gesture pull-to-refresh (tarik ke bawah).
    return RefreshIndicator(
      onRefresh: () => _muatManga(dariRefresh: true),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.58, // poster manga cenderung tinggi
        ),
        itemCount: _daftar.length,
        itemBuilder: (context, index) {
          final manga = _daftar[index];
          return MangaCard(
            manga: manga,
            onTap: () => _bukaDetail(manga),
            onLongPress: () => _simpanCepat(manga),
          );
        },
      ),
    );
  }
}
