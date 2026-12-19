import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';
import '../data/models/category.dart';

class CategoryViewModel extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  
  List<Category> _categories = [];
  bool _isLoading = false;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> maps = await db.query('categories');
      _categories = maps.map((e) => Category.fromMap(e)).toList();
    } catch (e) {
      debugPrint("Error fetching categories: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // TAMBAHKAN FUNGSI INI UNTUK MENYIMPAN DATA
  Future<bool> addCategory(Category category) async {
    try {
      final db = await _dbHelper.database;
      await db.insert('categories', category.toMap());
      return true; // Berhasil
    } catch (e) {
      debugPrint("Error adding category: $e");
      return false; // Gagal
    }
  }
}