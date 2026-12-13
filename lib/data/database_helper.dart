import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Tambahkan ini

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;

    // PERBAIKAN: Bedakan penanganan path untuk Web dan Mobile
    if (kIsWeb) {
      // Di Web, cukup gunakan nama filenya saja. 
      // sqflite_common_ffi_web akan menyimpannya di IndexedDB browser.
      path = 'pencatat_keuangan.db';
    } else {
      // Untuk Android/iOS
      path = join(await getDatabasesPath(), 'pencatat_keuangan.db');
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // Buat tabel kategori
        await db.execute('''
          CREATE TABLE categories(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            type TEXT
          )
        ''');
        
        // (Opsional) Jika Anda punya tabel transaksi, buat di sini juga
        // await db.execute('''CREATE TABLE transactions(...)''');
      },
    );
  }
}