import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/manga.dart';
import '../providers/koleksi_provider.dart';
import '../widgets/manga_card.dart';
import '../widgets/tracker_card.dart';

/// Halaman detail satu manga. Datanya diterima lewat constructor
/// dari halaman daftar, jadi tidak perlu memanggil API lagi.
class MangaDetailPage extends StatelessWidget {
  const MangaDetailPage({super.key, required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // watch: tombol dan tracker berubah otomatis saat koleksi berubah.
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
                // Tag sama dengan Hero di kartu grid/koleksi, jadi poster
                // beranimasi dari kartu ke posisi ini. Dipakai posterUrl yang
                // sama (sudah ada di cache) supaya animasinya mulus.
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
          // Animasi implisit: AnimatedSwitcher memberi efek fade + scale
          // saat tombol berganti antara "Simpan" dan "Hapus".
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: tersimpan
                ? OutlinedButton.icon(
                    key: const ValueKey('hapus'),
                    // read: hanya memanggil aksi, tidak berlangganan perubahan.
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
          // Tracker hanya muncul kalau manga sudah ada di koleksi.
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
