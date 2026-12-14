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

// halaman utama (daftar manga)
class MangaListPage extends StatefulWidget {
  const MangaListPage({
    super.key,
    required this.userId,
    required this.email,
    this.service,
  });

  final String userId;
  final String email;

  // service bisa diganti saat test
  final MangaService? service;

  @override
  State<MangaListPage> createState() => _MangaListPageState();
}

class _MangaListPageState extends State<MangaListPage> {
  late final MangaService _service;

  // state halaman
  bool _sedangMemuat = true;
  String? _pesanError;
  List<Manga> _daftar = [];

  // filter jenis
  String? _jenis;

  // filter genre
  String? _genre;

  // penanda request terakhir
  int _nomorPermintaan = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? MangaService();
    // ambil data manga
    _muatManga();
    // ambil data koleksi
    context.read<KoleksiProvider>().muat(widget.userId);
  }

  // ambil data dari api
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
      // abaikan respon lama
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

  // pilih jenis
  void _pilihJenis(String? jenis) {
    if (jenis == _jenis) return;
    setState(() => _jenis = jenis);
    _muatManga();
  }

  // pilih genre
  void _pilihGenre(String? genre) {
    if (genre == _genre) return;
    setState(() => _genre = genre);
    _muatManga();
  }

  void _bukaDetail(Manga manga) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => MangaDetailPage(manga: manga)));
  }

  // tekan lama untuk simpan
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
    // jumlah koleksi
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
      body: Column(
        children: [
          _buildFilterJenis(),
          _buildFilterGenre(),
          Expanded(child: _buildIsi()),
        ],
      ),
    );
  }

  // chip jenis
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

  // chip genre
  Widget _buildFilterGenre() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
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

  // tampilan sesuai keadaan data
  Widget _buildIsi() {
    // loading
    if (_sedangMemuat) {
      return const LoadingView(pesan: 'Memuat daftar manga...');
    }

    // error
    if (_pesanError != null) {
      return ErrorView(pesan: _pesanError!, onRetry: _muatManga);
    }

    // kosong
    if (_daftar.isEmpty) {
      return EmptyView(
        pesan: _jenis == null && _genre == null
            ? 'Belum ada manga untuk ditampilkan.'
            : 'Tidak ada judul untuk filter ini.',
      );
    }

    // data
    return RefreshIndicator(
      onRefresh: () => _muatManga(dariRefresh: true),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.58,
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
