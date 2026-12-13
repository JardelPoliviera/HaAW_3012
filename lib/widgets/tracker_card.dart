import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/bacaan.dart';
import '../providers/koleksi_provider.dart';

/// Kartu tracker di halaman detail: chapter terakhir dan status baca.
/// Hanya tampil kalau manga sudah ada di koleksi.
class TrackerCard extends StatelessWidget {
  const TrackerCard({super.key, required this.bacaan});

  final Bacaan bacaan;

  Future<void> _isiChapter(BuildContext context) async {
    final total = bacaan.manga.chapterCount;
    final hasil = await showDialog<int>(
      context: context,
      builder: (_) =>
          _DialogChapter(awal: bacaan.chapterTerakhir, total: total),
    );
    if (hasil != null && context.mounted) {
      await context.read<KoleksiProvider>().ubahChapter(bacaan.manga.id, hasil);
    }
  }

  /// Aksi tombol −/+. context.read dipanggil di sini (saat tombol ditekan),
  /// bukan di build(), karena read hanya untuk menjalankan aksi.
  void _ubahChapter(BuildContext context, int chapter) {
    context.read<KoleksiProvider>().ubahChapter(bacaan.manga.id, chapter);
  }

  @override
  Widget build(BuildContext context) {
    // Data yang ditampilkan berasal dari [bacaan], yang dikirim oleh
    // MangaDetailPage (halaman itu sudah memakai context.watch).
    final total = bacaan.manga.chapterCount;
    final chapter = bacaan.chapterTerakhir;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Progres baca', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton.filledTonal(
                  tooltip: 'Kurangi satu chapter',
                  onPressed: chapter > 0
                      ? () => _ubahChapter(context, chapter - 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: InkWell(
                    onTap: () => _isiChapter(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          Text(
                            total != null
                                ? 'Chapter $chapter / $total'
                                : 'Chapter $chapter',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Ketuk untuk mengisi',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton.filled(
                  tooltip: 'Tambah satu chapter',
                  onPressed: total == null || chapter < total
                      ? () => _ubahChapter(context, chapter + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            if (total != null && total > 0) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: chapter / total,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                semanticsLabel: 'Progres baca',
              ),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              // Key berubah saat status berubah (misalnya otomatis jadi
              // "Selesai"), sehingga dropdown dibuat ulang dengan nilai baru.
              key: ValueKey(bacaan.statusBaca),
              initialValue: bacaan.statusBaca,
              decoration: const InputDecoration(labelText: 'Status baca'),
              items: [
                for (final status in StatusBaca.semua)
                  DropdownMenuItem(
                    value: status,
                    child: Text(StatusBaca.label(status)),
                  ),
              ],
              onChanged: (status) {
                if (status == null) return;
                context.read<KoleksiProvider>().ubahStatus(
                  bacaan.manga.id,
                  status,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog untuk mengetik nomor chapter, dengan validasi.
class _DialogChapter extends StatefulWidget {
  const _DialogChapter({required this.awal, this.total});

  final int awal;
  final int? total;

  @override
  State<_DialogChapter> createState() => _DialogChapterState();
}

class _DialogChapterState extends State<_DialogChapter> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: '${widget.awal}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validasi(String? value) {
    final angka = int.tryParse(value ?? '');
    if (angka == null) return 'Masukkan angka';
    if (angka < 0) return 'Tidak boleh negatif';
    final total = widget.total;
    if (total != null && angka > total) return 'Maksimal $total chapter';
    return null;
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(int.parse(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Chapter terakhir dibaca'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'Nomor chapter',
            helperText: widget.total != null
                ? 'Total ${widget.total} chapter'
                : null,
          ),
          validator: _validasi,
          onFieldSubmitted: (_) => _simpan(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
