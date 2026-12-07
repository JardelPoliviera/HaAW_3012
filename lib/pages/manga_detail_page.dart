import 'package:flutter/material.dart';

import '../models/manga.dart';

/// Halaman detail satu manga. Datanya diterima lewat constructor
/// dari halaman daftar, jadi tidak perlu memanggil API lagi.
class MangaDetailPage extends StatelessWidget {
  const MangaDetailPage({super.key, required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(manga.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (manga.posterLargeUrl != null)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  manga.posterLargeUrl!,
                  height: 280,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.broken_image_outlined, size: 80),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            manga.title,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(manga.subtype)),
              Chip(label: Text(manga.statusLabel)),
              Chip(
                label: Text(manga.chapterCount != null
                    ? '${manga.chapterCount} chapter'
                    : 'Chapter: ?'),
              ),
              if (manga.averageRating != null)
                Chip(
                  avatar: const Icon(Icons.star, size: 18),
                  label: Text(manga.averageRating!.toStringAsFixed(1)),
                ),
            ],
          ),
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
