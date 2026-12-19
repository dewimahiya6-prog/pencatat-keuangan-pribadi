
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance =
      DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final String dbPath;

    if (kIsWeb) {
      dbPath = 'pencatat_keuangan.db';
    } else {
      dbPath = join(
        await getDatabasesPath(),
        'pencatat_keuangan.db',
      );
    }

    return await openDatabase(
      dbPath,
      version: 1,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(
    Database db,
    int version,
  ) async {

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL
          CHECK(type IN ('income', 'expense')),
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        amount REAL NOT NULL CHECK(amount > 0),
        date TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (category_id)
          REFERENCES categories(id)
          ON DELETE RESTRICT
      )
    ''');

    final now = DateTime.now().toIso8601String();

    await db.insert('categories', {
      'name': 'Makanan',
      'type': 'expense',
      'created_at': now,
    });

    await db.insert('categories', {
      'name': 'Transportasi',
      'type': 'expense',
      'created_at': now,
    });

    await db.insert('categories', {
      'name': 'Gaji',
      'type': 'income',
      'created_at': now,
    });

    await db.insert('categories', {
      'name': 'Belanja',
      'type': 'expense',
      'created_at': now,
    });
  }
}
