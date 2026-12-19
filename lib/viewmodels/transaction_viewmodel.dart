
import 'package:flutter/material.dart';
import '../data/models/transaction_model.dart';
import '../data/repositories/transaction_repository.dart';

class TransactionViewModel extends ChangeNotifier {
  final TransactionRepository _repository = TransactionRepository();

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getter untuk digunakan oleh View
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // 1. Mengambil semua transaksi
  Future<void> fetchTransactions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await _repository.getAllTransactions();
    } catch (e) {
      _errorMessage = 'Gagal mengambil data transaksi: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 2. Menambahkan transaksi
  Future<bool> addTransaction(TransactionModel transaction) async {
    try {
      _errorMessage = null;

      await _repository.insertTransaction(transaction);

      await fetchTransactions();

      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambahkan transaksi: $e';
      debugPrint(_errorMessage);
      notifyListeners();
      return false;
    }
  }

  // 3. Mengubah transaksi
  Future<bool> updateTransaction(TransactionModel transaction) async {
    try {
      _errorMessage = null;

      final result = await _repository.updateTransaction(transaction);

      if (result > 0) {
        await fetchTransactions();
        return true;
      }

      _errorMessage = 'Data transaksi tidak ditemukan.';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mengubah transaksi: $e';
      debugPrint(_errorMessage);
      notifyListeners();
      return false;
    }
  }

  // 4. Menghapus transaksi
  Future<bool> deleteTransaction(int id) async {
    try {
      _errorMessage = null;

      final result = await _repository.deleteTransaction(id);

      if (result > 0) {
        await fetchTransactions();
        return true;
      }

      _errorMessage = 'Data transaksi tidak ditemukan.';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal menghapus transaksi: $e';
      debugPrint(_errorMessage);
      notifyListeners();
      return false;
    }
  }

  // 5. Filter transaksi berdasarkan bulan
  Future<void> filterTransactions(String yearMonth) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions =
          await _repository.getTransactionsByMonth(yearMonth);
    } catch (e) {
      _errorMessage = 'Gagal memfilter transaksi: $e';
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 6. Menghapus filter dan menampilkan semua transaksi
  Future<void> clearFilter() async {
    await fetchTransactions();
  }
}
