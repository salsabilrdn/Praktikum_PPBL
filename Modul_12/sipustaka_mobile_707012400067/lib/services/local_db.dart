import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import '../models/loan.dart';
import '../models/user.dart';

// ============================================================
// DATABASE LOKAL (SQLITE)
// ============================================================
// Data yang harus tetap ada walaupun aplikasi ditutup atau tidak
// ada internet disimpan di file sipustaka.db pada perangkat.
//
// | Tabel    | Isi                                               |
// |----------|---------------------------------------------------|
// | session  | token + data user yang sedang login (1 baris)     |
// | settings | pengaturan, contoh: theme_mode = dark, last_sync  |
// | posts    | salinan (cache) artikel yang pernah dilihat       |

class LocalDb {
  // Singleton: hanya ada satu koneksi database di seluruh aplikasi
  LocalDb._();
  static final LocalDb instance = LocalDb._();

  Database? _db;

  /// Membuka database (hanya sekali, selanjutnya memakai yang sama)
  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'sipustaka.db');

    return openDatabase(
      path,
      version: 1,
      // onCreate hanya dijalankan saat database pertama kali dibuat
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE session (
            id INTEGER PRIMARY KEY,
            token TEXT NOT NULL,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            login_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE TABLE books (id INTEGER PRIMARY KEY, judul TEXT NOT NULL, penulis TEXT NOT NULL, penerbit TEXT NOT NULL, tahun_terbit INTEGER NOT NULL, stok INTEGER NOT NULL, cover_url TEXT, cover_name TEXT)',
        );
        await db.execute(
          'CREATE TABLE loans (id INTEGER PRIMARY KEY, book_id INTEGER NOT NULL, user_id INTEGER NOT NULL, tanggal_pinjam TEXT NOT NULL, tanggal_kembali TEXT, status TEXT NOT NULL, book_json TEXT)',
        );
      },
    );
  }

  // ----------------------------------------------------------
  // 1. SESI LOGIN (tabel session)
  // ----------------------------------------------------------

  /// Menyimpan token + data user setelah login berhasil.
  /// id selalu 1, sehingga hanya ada satu sesi yang tersimpan.
  Future<void> saveSession(String token, User user) async {
    final db = await database;
    await db.insert('session', {
      'id': 1,
      'token': token,
      ...user.toMap(), // user_id, name, email
      'login_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> getToken() async {
    final db = await database;
    final rows = await db.query('session', where: 'id = 1');
    return rows.isEmpty ? null : rows.first['token'] as String;
  }

  /// Data user yang tersimpan (dipakai saat offline)
  Future<User?> getSessionUser() async {
    final db = await database;
    final rows = await db.query('session', where: 'id = 1');
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  /// Memperbarui data user tanpa mengganti token
  Future<void> updateSessionUser(User user) async {
    final db = await database;
    await db.update('session', user.toMap(), where: 'id = 1');
  }

  /// Menghapus sesi (logout / token tidak berlaku)
  Future<void> clearSession() async {
    final db = await database;
    await db.delete('session');
  }

  // ----------------------------------------------------------
  // 2. PENGATURAN (tabel settings)
  // ----------------------------------------------------------
  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Waktu sinkronisasi terakhir (disimpan di tabel settings)
  Future<DateTime?> getLastSync() async {
    final value = await getSetting('last_sync');
    return value == null ? null : DateTime.tryParse(value);
  }

  Future<void> saveLastSync(DateTime time) =>
      saveSetting('last_sync', time.toIso8601String());

  Future<List<Book>> getBooks() async => (await (await database).query(
    'books',
    orderBy: 'id DESC',
  )).map(Book.fromMap).toList();
  Future<Book?> getBook(int id) async {
    final rows = await (await database).query(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : Book.fromMap(rows.first);
  }

  Future<void> saveBook(Book book) async => (await database).insert(
    'books',
    book.toMap(),
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
  Future<void> deleteBook(int id) async =>
      (await database).delete('books', where: 'id = ?', whereArgs: [id]);
  Future<void> replaceBooks(List<Book> books) async {
    await (await database).transaction((txn) async {
      await txn.delete('books');
      final batch = txn.batch();
      for (final book in books) {
        batch.insert('books', book.toMap());
      }
      await batch.commit(noResult: true);
      await txn.insert('settings', {
        'key': 'last_sync',
        'value': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<List<Loan>> getLoans(int userId) async =>
      (await (await database).query(
        'loans',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'id DESC',
      )).map(Loan.fromMap).toList();
  Future<void> replaceLoans(int userId, List<Loan> loans) async {
    await (await database).transaction((txn) async {
      await txn.delete('loans', where: 'user_id = ?', whereArgs: [userId]);
      final batch = txn.batch();
      for (final loan in loans.where((e) => e.userId == userId)) {
        batch.insert(
          'loans',
          loan.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      batch.insert('settings', {
        'key': 'loans_sync_$userId',
        'value': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await batch.commit(noResult: true);
    });
  }
}
