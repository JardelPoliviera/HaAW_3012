import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/bacaan.dart';

/// Kontrak penyimpanan koleksi. Provider hanya bergantung pada kontrak ini,
/// sehingga saat pengujian bisa diganti versi palsu (tanpa database asli).
abstract class BacaanRepository {
  Future<List<Bacaan>> ambilSemua(String userId);
  Future<Bacaan> tambah(Bacaan bacaan);
  Future<void> perbarui(Bacaan bacaan);
  Future<void> hapus(String userId, String mangaId);
}

/// Implementasi BacaanRepository dengan SQLite (package sqflite).
/// Data tetap ada walaupun aplikasi ditutup.
class DatabaseService implements BacaanRepository {
  static const String namaFile = 'haaw.db';
  static const int versi = 1;
  static const String tabel = 'bacaan';

  Database? _db;

  /// Database dibuka sekali lalu dipakai ulang (lazy).
  Future<Database> get _database async {
    _db ??= await openDatabase(
      join(await getDatabasesPath(), namaFile),
      version: versi,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tabel (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id TEXT NOT NULL,
            manga_id TEXT NOT NULL,
            judul TEXT NOT NULL,
            sinopsis TEXT,
            subtype TEXT,
            status_terbit TEXT,
            rating REAL,
            total_chapter INTEGER,
            tanggal_mulai TEXT,
            poster_url TEXT,
            poster_besar_url TEXT,
            chapter_terakhir INTEGER NOT NULL DEFAULT 0,
            status_baca TEXT NOT NULL DEFAULT 'ingin_dibaca',
            ditambahkan_pada TEXT NOT NULL,
            UNIQUE(user_id, manga_id)
          )
        ''');
      },
    );
    return _db!;
  }

  @override
  Future<List<Bacaan>> ambilSemua(String userId) async {
    final db = await _database;
    // Pakai ? (parameter), bukan menyambung string, supaya aman.
    final rows = await db.query(
      tabel,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'ditambahkan_pada DESC',
    );
    return rows.map(Bacaan.fromMap).toList();
  }

  @override
  Future<Bacaan> tambah(Bacaan bacaan) async {
    final db = await _database;
    final id = await db.insert(
      tabel,
      bacaan.toMap(),
      // Kalau manga yang sama sudah ada untuk user ini, abaikan.
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    return bacaan.copyWith(id: id);
  }

  @override
  Future<void> perbarui(Bacaan bacaan) async {
    final db = await _database;
    await db.update(
      tabel,
      bacaan.toMap(),
      where: 'user_id = ? AND manga_id = ?',
      whereArgs: [bacaan.userId, bacaan.manga.id],
    );
  }

  @override
  Future<void> hapus(String userId, String mangaId) async {
    final db = await _database;
    await db.delete(
      tabel,
      where: 'user_id = ? AND manga_id = ?',
      whereArgs: [userId, mangaId],
    );
  }
}
