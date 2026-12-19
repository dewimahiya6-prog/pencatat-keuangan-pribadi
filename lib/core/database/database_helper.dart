import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

 Future<Database> _initDatabase() async {
  final String dbPath;
  if (kIsWeb) {
    // Di Web, cukup pakai nama database (tanpa path file)
    dbPath = 'pencatat_keuangan.db';
  } else {
    // Di Android/desktop tetap pakai getDatabasesPath
    dbPath = join(await getDatabasesPath(), 'pencatat_keuangan.db');
  }

  return openDatabase(
    dbPath,
    version: 2,
    onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: _onCreate,
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        final columns = await db.rawQuery('PRAGMA table_info(categories)');
        final hasCreatedAt = columns.any((c) => c['name'] == 'created_at');
        if (!hasCreatedAt) {
          await db.execute("ALTER TABLE categories ADD COLUMN created_at TEXT NOT NULL DEFAULT ''");
        }
        final txColumns = await db.rawQuery('PRAGMA table_info(transactions)');
        if (txColumns.isEmpty) await _createTransactions(db);
      }
    },
  );
}

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL CHECK(type IN ('income', 'expense')),
        created_at TEXT NOT NULL
      )
    ''');
    await _createTransactions(db);
    final now = DateTime.now().toIso8601String();
    for (final item in [
      {'name': 'Makanan', 'type': 'expense'},
      {'name': 'Transportasi', 'type': 'expense'},
      {'name': 'Gaji', 'type': 'income'},
      {'name': 'Belanja', 'type': 'expense'},
    ]) {
      await db.insert('categories', {...item, 'created_at': now});
    }
  }

  Future<void> _createTransactions(Database db) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        amount REAL NOT NULL CHECK(amount > 0),
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY(category_id) REFERENCES categories(id) ON DELETE RESTRICT
      )
    ''');
  }
}
