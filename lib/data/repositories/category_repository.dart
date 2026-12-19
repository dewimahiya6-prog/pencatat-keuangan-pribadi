import '../../core/database/database_helper.dart';
import '../models/category.dart';

class CategoryRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<Category>> getAllCategories() async {
    final db = await _dbHelper.database;
    final rows = await db.query('categories', orderBy: 'name COLLATE NOCASE');
    return rows.map(Category.fromMap).toList();
  }

  Future<int> insertCategory(Category category) async {
    final db = await _dbHelper.database;
    return db.insert('categories', category.toMap());
  }

  Future<int> updateCategory(Category category) async {
    final db = await _dbHelper.database;
    return db.update('categories', category.toMap(),
      where: 'id = ?', whereArgs: [category.id]);
  }

  Future<int> deleteCategory(int id) async {
    final db = await _dbHelper.database;
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> isUsed(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query('transactions',
      columns: ['id'], where: 'category_id = ?', whereArgs: [id], limit: 1);
    return rows.isNotEmpty;
  }
}
