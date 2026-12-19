import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../core/database/database_helper.dart'; // Sesuaikan path ini jika folder database-mu berbeda

class SummaryViewModel extends ChangeNotifier {
  double _totalPemasukan = 0.0;
  double _totalPengeluaran = 0.0;
  bool _isLoading = false;

  // Getter untuk diakses oleh UI (HomeView)
  double get totalPemasukan => _totalPemasukan;
  double get totalPengeluaran => _totalPengeluaran;
  double get saldo => _totalPemasukan - _totalPengeluaran;
  bool get isLoading => _isLoading;

  // Fungsi untuk menghitung total dari SQLite
  Future<void> hitungRingkasan() async {
    _isLoading = true;
    notifyListeners(); // Beritahu UI untuk menampilkan loading

    try {
      final db = await DatabaseHelper().database;

      // Query SUM untuk Pemasukan (Income)
      final List<Map<String, dynamic>> hasilPemasukan = await db.rawQuery(
          "SELECT SUM(amount) as total FROM transactions WHERE type = 'income'");
      
      // Query SUM untuk Pengeluaran (Expense)
      final List<Map<String, dynamic>> hasilPengeluaran = await db.rawQuery(
          "SELECT SUM(amount) as total FROM transactions WHERE type = 'expense'");

      // Ambil nilai totalnya. Jika null (belum ada data), jadikan 0.0
      _totalPemasukan = (hasilPemasukan.first['total'] as num?)?.toDouble() ?? 0.0;
      _totalPengeluaran = (hasilPengeluaran.first['total'] as num?)?.toDouble() ?? 0.0;

    } catch (e) {
      debugPrint('Pesan debug');
    } finally {
      _isLoading = false;
      notifyListeners(); // Beritahu UI kalau data sudah siap ditampilkan
    }
  }
}