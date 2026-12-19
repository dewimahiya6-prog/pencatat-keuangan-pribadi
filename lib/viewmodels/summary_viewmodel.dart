import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';

class SummaryViewModel extends ChangeNotifier {
  double _totalPemasukan = 0;
  double _totalPengeluaran = 0;
  bool _isLoading = false;
  double get totalPemasukan => _totalPemasukan;
  double get totalPengeluaran => _totalPengeluaran;
  double get saldo => _totalPemasukan - _totalPengeluaran;
  bool get isLoading => _isLoading;

  Future<void> hitungRingkasan() async {
    _isLoading = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper().database;
      final rows = await db.rawQuery('''
        SELECT c.type AS type, COALESCE(SUM(t.amount), 0) AS total
        FROM transactions t
        INNER JOIN categories c ON c.id = t.category_id
        GROUP BY c.type
      ''');
      _totalPemasukan = 0;
      _totalPengeluaran = 0;
      for (final row in rows) {
        final total = (row['total'] as num).toDouble();
        if (row['type'] == 'income') _totalPemasukan = total;
        if (row['type'] == 'expense') _totalPengeluaran = total;
      }
    } catch (e) {
      debugPrint('Error menghitung ringkasan: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
