import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/category.dart';
import '../../data/models/transaction_model.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';

class TransactionFormView extends StatefulWidget {
  final TransactionModel? transaction;

  const TransactionFormView({
    super.key,
    this.transaction,
  });

  @override
  State<TransactionFormView> createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<TransactionFormView> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  bool get isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    // Mengisi data ketika form digunakan untuk mengedit transaksi.
    if (widget.transaction != null) {
      final transaction = widget.transaction!;

      _amountController.text = transaction.amount.toString();
      _noteController.text = transaction.note ?? '';
      _selectedCategoryId = transaction.categoryId;

      _selectedDate = DateTime.tryParse(transaction.date) ?? DateTime.now();
    }

    // Mengambil daftar kategori dari SQLite.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CategoryViewModel>().fetchCategories();
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Mengubah tanggal menjadi format YYYY-MM-DD.
  String _formatDate(DateTime date) {
    final year = date.year;
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // Memilih tanggal transaksi.
  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null && mounted) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  // Menyimpan transaksi baru atau memperbarui transaksi.
  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final transaction = TransactionModel(
      id: widget.transaction?.id,
      categoryId: _selectedCategoryId!,
      amount: double.parse(_amountController.text.trim()),
      date: _formatDate(_selectedDate),
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
    );

    try {
      final viewModel = context.read<TransactionViewModel>();

      final success = isEditing
          ? await viewModel.updateTransaction(transaction)
          : await viewModel.addTransaction(transaction);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Transaksi berhasil diperbarui!'
                  : 'Transaksi berhasil disimpan!',
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              viewModel.errorMessage ?? 'Gagal menyimpan transaksi.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Transaksi' : 'Tambah Transaksi',
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Input nominal transaksi.
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Nominal',
                  hintText: 'Contoh: 50000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.money),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nominal tidak boleh kosong';
                  }

                  final amount = double.tryParse(value.trim());

                  if (amount == null || amount <= 0) {
                    return 'Nominal harus lebih dari 0';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Dropdown kategori dari database SQLite.
              Consumer<CategoryViewModel>(
                builder: (context, categoryVM, child) {
                  if (categoryVM.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final categories = categoryVM.categories;

                  final selectedId = categories.any(
                    (category) => category.id == _selectedCategoryId,
                  )
                      ? _selectedCategoryId
                      : null;

                  return DropdownButtonFormField<int>(
                    initialValue: selectedId,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.category),
                    ),
                    hint: const Text('Pilih Kategori'),
                    items: categories
                        .where(
                      (category) => category.id != null,
                    )
                        .map((Category category) {
                      return DropdownMenuItem<int>(
                        value: category.id,
                        child: Text(category.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Kategori wajib dipilih';
                      }

                      return null;
                    },
                  );
                },
              ),

              const SizedBox(height: 16),

              // Pemilihan tanggal transaksi.
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    _formatDate(_selectedDate),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Input catatan transaksi.
              TextFormField(
                controller: _noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  hintText: 'Misalnya: Beli makan siang',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
              ),

              const SizedBox(height: 24),

              // Tombol simpan transaksi.
              ElevatedButton(
                onPressed: _isSaving ? null : _saveTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : Text(
                        isEditing ? 'Simpan Perubahan' : 'Simpan Transaksi',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
