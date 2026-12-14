import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/manga.dart';
import '../providers/koleksi_provider.dart';
import '../widgets/manga_card.dart';
import '../widgets/tracker_card.dart';

// halaman detail manga
class MangaDetailPage extends StatelessWidget {
  const MangaDetailPage({super.key, required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bacaan = context.watch<KoleksiProvider>().cari(manga.id);
    final tersimpan = bacaan != null;

    return Scaffold(
      appBar: AppBar(title: Text(manga.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 280,
                width: 190,
                // animasi hero poster
                child: Hero(
                  tag: heroTagPoster(manga.id),
                  child: MangaPoster(
                    url: manga.posterUrl ?? manga.posterLargeUrl,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            manga.title,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(manga.subtype)),
              Chip(label: Text(manga.statusLabel)),
              Chip(
                label: Text(
                  manga.chapterCount != null
                      ? '${manga.chapterCount} chapter'
                      : 'Chapter: ?',
                ),
              ),
              if (manga.averageRating != null)
                Chip(
                  avatar: const Icon(Icons.star, size: 18),
                  label: Text(manga.averageRating!.toStringAsFixed(1)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          // animasi tombol simpan/hapus
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: tersimpan
                ? OutlinedButton.icon(
                    key: const ValueKey('hapus'),
                    onPressed: () =>
                        context.read<KoleksiProvider>().toggle(manga),
                    icon: const Icon(Icons.bookmark_remove_outlined),
                    label: const Text('Hapus dari koleksi'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  )
                : FilledButton.icon(
                    key: const ValueKey('simpan'),
                    onPressed: () =>
                        context.read<KoleksiProvider>().toggle(manga),
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Simpan ke koleksi'),
                  ),
          ),
          // tracker baca
          if (bacaan != null) ...[
            const SizedBox(height: 12),
            TrackerCard(bacaan: bacaan),
          ],
          const SizedBox(height: 16),
          Text('Sinopsis', style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            manga.synopsis.isEmpty ? 'Belum ada sinopsis.' : manga.synopsis,
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
