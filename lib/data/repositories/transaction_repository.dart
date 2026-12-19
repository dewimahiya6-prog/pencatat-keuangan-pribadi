import '../../core/database/database_helper.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT t.*, c.name AS category_name, c.type AS category_type
      FROM transactions t
      JOIN categories c ON c.id = t.category_id
      ORDER BY t.date DESC, t.id DESC
    ''');
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    return db.insert('transactions', transaction.toMap());
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await _dbHelper.database;
    return db.update('transactions', transaction.toMap(),
      where: 'id = ?', whereArgs: [transaction.id]);
  }

  Future<int> deleteTransaction(int id) async {
    final db = await _dbHelper.database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<TransactionModel>> getTransactionsByMonth(String yearMonth) async {
    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT t.*, c.name AS category_name, c.type AS category_type
      FROM transactions t JOIN categories c ON c.id = t.category_id
      WHERE t.date LIKE ? ORDER BY t.date DESC
    ''', ['$yearMonth%']);
    return rows.map(TransactionModel.fromMap).toList();
  }
}
