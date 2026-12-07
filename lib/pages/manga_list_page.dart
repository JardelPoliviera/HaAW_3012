import 'package:flutter/material.dart';

import '../models/manga.dart';
import '../services/manga_service.dart';
import 'manga_detail_page.dart';
import 'profile_page.dart';

/// Halaman utama: daftar manga terpopuler dari Kitsu API.
class MangaListPage extends StatefulWidget {
  const MangaListPage({super.key, required this.email});

  /// Email pengguna, diterima dari halaman login lewat constructor.
  final String email;

  @override
  State<MangaListPage> createState() => _MangaListPageState();
}

class _MangaListPageState extends State<MangaListPage> {
  final _service = MangaService();
  late Future<List<Manga>> _futureManga;

  @override
  void initState() {
    super.initState();
    // Future dibuat sekali di initState, bukan di build,
    // supaya API tidak dipanggil ulang setiap kali build.
    _futureManga = _service.fetchPopularManga();
  }

  void _bukaDetail(Manga manga) {
    // Objek manga dikirim ke halaman detail lewat constructor.
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MangaDetailPage(manga: manga)),
    );
  }

  void _bukaProfil() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProfilePage(email: widget.email)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HaAW'),
        actions: [
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.person_outline),
            onPressed: _bukaProfil,
          ),
        ],
      ),
      body: FutureBuilder<List<Manga>>(
        future: _futureManga,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final daftar = snapshot.data ?? [];
          return ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final manga = daftar[index];
              return ListTile(
                title: Text(manga.title),
                subtitle: Text('${manga.subtype} • ${manga.statusLabel}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _bukaDetail(manga),
              );
            },
          );
        },
      ),
    );
  }
}
