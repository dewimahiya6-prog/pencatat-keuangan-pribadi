import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/category.dart';
import '../../data/models/transaction_model.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import 'transaction_form_view.dart';

class TransactionListView extends StatefulWidget {
  const TransactionListView({super.key});

  @override
  State<TransactionListView> createState() => _TransactionListViewState();
}

class _TransactionListViewState extends State<TransactionListView> {
  String _selectedMonth = 'Semua Bulan';
  String _selectedType = 'Semua Jenis';

  final List<String> _months = [
    'Semua Bulan',
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  final List<String> _types = [
    'Semua Jenis',
    'Pemasukan',
    'Pengeluaran',
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TransactionViewModel>().fetchTransactions();
        context.read<CategoryViewModel>().fetchCategories();
      }
    });
  }

  // Mengubah nama bulan menjadi angka.
  String _getMonthNumber(String month) {
    final index = _months.indexOf(month);

    return index.toString().padLeft(2, '0');
  }

  // Menampilkan nominal dalam format Rupiah.
  String _formatRupiah(double amount) {
    final value = amount.toStringAsFixed(0);
    final buffer = StringBuffer();

    for (int i = 0; i < value.length; i++) {
      if (i > 0 && (value.length - i) % 3 == 0) {
        buffer.write('.');
      }

      buffer.write(value[i]);
    }

    return 'Rp $buffer';
  }

  // Menghapus transaksi setelah konfirmasi.
  Future<void> _deleteTransaction(
    TransactionModel transaction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Transaksi'),
          content: const Text(
            'Apakah kamu yakin ingin menghapus transaksi ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    if (transaction.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID transaksi tidak ditemukan.'),
        ),
      );
      return;
    }

    final success = await context
        .read<TransactionViewModel>()
        .deleteTransaction(transaction.id!);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Transaksi berhasil dihapus!'
              : 'Gagal menghapus transaksi.',
        ),
        backgroundColor: success ? Colors.green : Colors.red,
      ),
    );
  }

  // Membuka halaman edit transaksi.
  Future<void> _editTransaction(
    TransactionModel transaction,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionFormView(
          transaction: transaction,
        ),
      ),
    );

    if (mounted) {
      context.read<TransactionViewModel>().fetchTransactions();
    }
  }

  // Menampilkan menu edit dan hapus.
  void _showTransactionMenu(TransactionModel transaction) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.edit,
                  color: Colors.blue,
                ),
                title: const Text('Edit Transaksi'),
                onTap: () {
                  Navigator.pop(context);
                  _editTransaction(transaction);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete,
                  color: Colors.red,
                ),
                title: const Text('Hapus Transaksi'),
                onTap: () {
                  Navigator.pop(context);
                  _deleteTransaction(transaction);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Transaksi'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          // Filter bulan dan jenis transaksi.
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedMonth,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Bulan',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                    ),
                    items: _months.map((month) {
                      return DropdownMenuItem(
                        value: month,
                        child: Text(
                          month,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        _selectedMonth = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Jenis',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 12,
                      ),
                    ),
                    items: _types.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(
                          type,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        _selectedType = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          // Daftar transaksi.
          Expanded(
            child: Consumer2<TransactionViewModel, CategoryViewModel>(
              builder: (
                context,
                transactionVM,
                categoryVM,
                child,
              ) {
                if (transactionVM.isLoading || categoryVM.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (transactionVM.errorMessage != null) {
                  return Center(
                    child: Text(
                      transactionVM.errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                final transactions = transactionVM.transactions;

                final categories = categoryVM.categories;

                // Menghubungkan transaksi dengan kategori.
                final filteredTransactions = transactions.where((transaction) {
                  final category = categories.firstWhere(
                    (item) => item.id == transaction.categoryId,
                    orElse: () => Category(
                      id: transaction.categoryId,
                      name: 'Kategori tidak ditemukan',
                      type: 'expense',
                      createdAt: '',
                    ),
                  );

                  // Filter bulan.
                  if (_selectedMonth != 'Semua Bulan') {
                    final monthNumber = _getMonthNumber(_selectedMonth);

                    if (!transaction.date.startsWith(
                      '${DateTime.now().year}-$monthNumber',
                    )) {
                      return false;
                    }
                  }

                  // Filter jenis transaksi.
                  if (_selectedType == 'Pemasukan' &&
                      category.type != 'income') {
                    return false;
                  }

                  if (_selectedType == 'Pengeluaran' &&
                      category.type != 'expense') {
                    return false;
                  }

                  return true;
                }).toList();

                if (filteredTransactions.isEmpty) {
                  return const Center(
                    child: Text(
                      'Belum ada transaksi. Yuk tambah!',
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredTransactions.length,
                  itemBuilder: (context, index) {
                    final transaction = filteredTransactions[index];

                    final category = categories.firstWhere(
                      (item) => item.id == transaction.categoryId,
                      orElse: () => Category(
                        id: transaction.categoryId,
                        name: 'Kategori tidak ditemukan',
                        type: 'expense',
                        createdAt: '',
                      ),
                    );

                    final isIncome = category.type == 'income';

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isIncome
                              ? Colors.green.shade100
                              : Colors.red.shade100,
                          child: Icon(
                            isIncome
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: isIncome ? Colors.green : Colors.red,
                          ),
                        ),
                        title: Text(
                          transaction.note?.isNotEmpty == true
                              ? transaction.note!
                              : category.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${category.name} • ${transaction.date}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${isIncome ? '+' : '-'}${_formatRupiah(transaction.amount)}',
                              style: TextStyle(
                                color: isIncome ? Colors.green : Colors.red,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                _showTransactionMenu(transaction);
                              },
                              icon: const Icon(Icons.more_vert),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      // Tombol tambah transaksi.
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
onPressed: () async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) =>
          const TransactionFormView(),
    ),
  );

  if (!context.mounted) return;

  context
      .read<TransactionViewModel>()
      .fetchTransactions();
},
        child: const Icon(Icons.add),
      ),
    );
  }
}
