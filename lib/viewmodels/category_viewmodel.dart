import 'package:flutter/material.dart';
import '../data/models/category.dart';
import '../data/repositories/category_repository.dart';

class CategoryViewModel extends ChangeNotifier {
  final CategoryRepository _repository = CategoryRepository();
  List<Category> _categories = [];
  bool _isLoading = false;
  List<Category> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;

  Future<void> fetchCategories() async {
    _isLoading = true;
    notifyListeners();
    try { _categories = await _repository.getAllCategories(); }
    catch (e) { debugPrint('Gagal mengambil kategori: $e'); }
    finally { _isLoading = false; notifyListeners(); }
  }

  Future<bool> addCategory(Category category) async {
    try {
      await _repository.insertCategory(category);
      await fetchCategories();
      return true;
    } catch (e) { debugPrint('Gagal menambah kategori: $e'); return false; }
  }

  Future<bool> updateCategory(Category category) async {
    try {
      final changed = await _repository.updateCategory(category);
      await fetchCategories();
      return changed > 0;
    } catch (e) { debugPrint('Gagal mengubah kategori: $e'); return false; }
  }

  Future<bool> deleteCategory(int id) async {
    try {
      if (await _repository.isUsed(id)) return false;
      final deleted = await _repository.deleteCategory(id);
      await fetchCategories();
      return deleted > 0;
    } catch (e) { debugPrint('Gagal menghapus kategori: $e'); return false; }
  }
}
