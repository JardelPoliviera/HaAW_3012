import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/manga.dart';
import '../providers/koleksi_provider.dart';

/// Tag Hero untuk poster satu manga (dipakai di grid, koleksi, dan detail).
String heroTagPoster(String mangaId) => 'poster-$mangaId';

/// Kartu satu manga di dalam grid: poster, judul, dan rating.
class MangaCard extends StatelessWidget {
  const MangaCard({
    super.key,
    required this.manga,
    required this.onTap,
    this.onLongPress,
  });

  final Manga manga;
  final VoidCallback onTap;

  /// Gesture tekan lama (dipakai untuk simpan cepat ke koleksi).
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // select: kartu hanya rebuild kalau status manga INI di koleksi berubah.
    final tersimpan = context.select<KoleksiProvider, bool>(
      (koleksi) => koleksi.ada(manga.id),
    );

    return Card(
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Hero: poster "terbang" ke halaman detail.
                  // Tag harus sama dengan Hero di MangaDetailPage.
                  Hero(
                    tag: heroTagPoster(manga.id),
                    child: MangaPoster(url: manga.posterUrl),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    // Animasi implisit: tanda bookmark membesar/mengecil
                    // dengan halus saat disimpan/dihapus.
                    child: AnimatedScale(
                      scale: tersimpan ? 1 : 0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutBack,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Icon(
                          Icons.bookmark,
                          size: 16,
                          color: Theme.of(context).colorScheme.onPrimary,
                          semanticLabel: tersimpan ? 'Ada di koleksi' : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: Text(
                manga.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: Row(
                children: [
                  const Icon(Icons.star, size: 16, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    manga.averageRating?.toStringAsFixed(1) ?? '-',
                    style: textTheme.bodySmall,
                  ),
                  const Spacer(),
                  Text(manga.subtype, style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gambar poster dari internet dengan loadingBuilder dan errorBuilder.
class MangaPoster extends StatelessWidget {
  const MangaPoster({super.key, required this.url, this.fit = BoxFit.cover});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Kalau URL kosong, langsung tampilkan gambar pengganti.
    if (url == null) return _placeholder(colorScheme);

    return Image.network(
      url!,
      fit: fit,
      // Selama gambar diunduh, tampilkan indikator progres.
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child; // sudah selesai
        final total = progress.expectedTotalBytes;
        return Container(
          color: colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: CircularProgressIndicator(
            value: total != null
                ? progress.cumulativeBytesLoaded / total
                : null,
          ),
        );
      },
      // Kalau gagal (misalnya offline), tampilkan ikon gambar rusak.
      errorBuilder: (context, error, stackTrace) => _placeholder(colorScheme),
    );
  }

  Widget _placeholder(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        size: 40,
        color: colorScheme.onSurfaceVariant,
        semanticLabel: 'Gambar tidak tersedia',
      ),
    );
  }
}
