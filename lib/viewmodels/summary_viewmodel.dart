
import 'package:flutter/material.dart';
import '../core/database/database_helper.dart';

class SummaryViewModel extends ChangeNotifier {
  double _totalPemasukan = 0.0;
  double _totalPengeluaran = 0.0;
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

      final hasilPemasukan = await db.rawQuery('''
        SELECT COALESCE(SUM(t.amount), 0) AS total
        FROM transactions t
        JOIN categories c ON t.category_id = c.id
        WHERE c.type = 'income'
      ''');

      final hasilPengeluaran = await db.rawQuery('''
        SELECT COALESCE(SUM(t.amount), 0) AS total
        FROM transactions t
        JOIN categories c ON t.category_id = c.id
        WHERE c.type = 'expense'
      ''');

      _totalPemasukan =
          (hasilPemasukan.first['total'] as num).toDouble();

      _totalPengeluaran =
          (hasilPengeluaran.first['total'] as num).toDouble();
    } catch (e) {
      debugPrint('Gagal menghitung ringkasan: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
