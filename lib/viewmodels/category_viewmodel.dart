
import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';
import '../data/models/category.dart';

class CategoryViewModel extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  List<Category> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Mengambil seluruh data kategori dari SQLite
  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      final maps = await db.query(
        'categories',
        orderBy: 'id DESC',
      );

      _categories = maps
          .map((map) => Category.fromMap(map))
          .toList();
    } catch (e) {
      _errorMessage = 'Gagal mengambil kategori: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan kategori
  Future<bool> addCategory(Category category) async {
    try {
      final db = await _dbHelper.database;

      await db.insert(
        'categories',
        category.toMap(),
      );

      await fetchCategories();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan kategori: $e';
      debugPrint(_errorMessage);
      notifyListeners();
      return false;
    }
  }

  // Mengedit kategori
  Future<bool> updateCategory(Category category) async {
    if (category.id == null) {
      _errorMessage = 'ID kategori tidak ditemukan.';
      notifyListeners();
      return false;
    }

    try {
      final db = await _dbHelper.database;

      final result = await db.update(
        'categories',
        category.toMap(),
        where: 'id = ?',
        whereArgs: [category.id],
      );

      if (result == 0) {
        _errorMessage = 'Kategori tidak ditemukan.';
        notifyListeners();
        return false;
      }

      await fetchCategories();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah kategori: $e';
      debugPrint(_errorMessage);
      notifyListeners();
      return false;
    }
  }

  // Menghapus kategori
  Future<bool> deleteCategory(int id) async {
    try {
      final db = await _dbHelper.database;

      await db.delete(
        'categories',
        where: 'id = ?',
        whereArgs: [id],
      );

      await fetchCategories();
      return true;
    } catch (e) {
      _errorMessage =
          'Kategori tidak dapat dihapus karena masih digunakan '
          'atau terjadi kesalahan database.';

      debugPrint('Error deleting category: $e');
      notifyListeners();
      return false;
    }
  }
}
