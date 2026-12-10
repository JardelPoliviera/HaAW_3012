import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bacaan.dart';
import '../models/manga.dart';
import '../providers/koleksi_provider.dart';
import '../widgets/manga_card.dart';
import '../widgets/state_views.dart';
import 'manga_detail_page.dart';

/// Halaman koleksi bacaan milik pengguna (data dari SQLite).
class KoleksiPage extends StatelessWidget {
  const KoleksiPage({super.key});

  void _bukaDetail(BuildContext context, Manga manga) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => MangaDetailPage(manga: manga)));
  }

  /// Menghapus dari koleksi lalu menampilkan SnackBar dengan tombol "Batal".
  void _hapusDenganBatal(BuildContext context, Bacaan bacaan) {
    // read: hanya menjalankan aksi, tidak perlu rebuild.
    final koleksi = context.read<KoleksiProvider>();
    koleksi.hapus(bacaan.manga.id);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${bacaan.manga.title} dihapus dari koleksi'),
          action: SnackBarAction(
            label: 'Batal',
            onPressed: () => koleksi.kembalikan(bacaan),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    // watch: halaman ini dibangun ulang setiap isi koleksi berubah.
    final koleksi = context.watch<KoleksiProvider>();
    final items = koleksi.items;

    return Scaffold(
      appBar: AppBar(title: Text('Koleksi (${koleksi.jumlah})')),
      body: items.isEmpty
          ? const EmptyView(
              icon: Icons.bookmark_border,
              pesan:
                  'Koleksi masih kosong.\n'
                  'Buka detail manga lalu tekan "Simpan ke koleksi".',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final bacaan = items[index];
                final manga = bacaan.manga;
                // Gesture swipe-to-delete: geser item ke kiri untuk menghapus.
                return Dismissible(
                  key: ValueKey(manga.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Icon(
                      Icons.delete,
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                  onDismissed: (_) => _hapusDenganBatal(context, bacaan),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        width: 48,
                        height: 68,
                        child: Hero(
                          tag: heroTagPoster(manga.id),
                          child: MangaPoster(url: manga.posterUrl),
                        ),
                      ),
                    ),
                    title: Text(
                      manga.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${StatusBaca.label(bacaan.statusBaca)} • '
                          'Ch. ${bacaan.chapterTerakhir}'
                          '${manga.chapterCount != null ? '/${manga.chapterCount}' : ''}',
                        ),
                        if (manga.chapterCount != null &&
                            manga.chapterCount! > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: LinearProgressIndicator(
                              value:
                                  bacaan.chapterTerakhir / manga.chapterCount!,
                            ),
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      tooltip: 'Hapus dari koleksi',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _hapusDenganBatal(context, bacaan),
                    ),
                    onTap: () => _bukaDetail(context, manga),
                  ),
                );
              },
            ),
    );
  }
}
