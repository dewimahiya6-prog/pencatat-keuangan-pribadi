import 'package:flutter/material.dart';
import '../../data/models/category.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/transaction_repository.dart';

class TransactionFormView extends StatefulWidget {
  const TransactionFormView({super.key});
  @override
  State<TransactionFormView> createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<TransactionFormView> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _categoryRepository = CategoryRepository();
  final _transactionRepository = TransactionRepository();
  List<Category> _categories = [];
  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() { super.initState(); _loadCategories(); }

  Future<void> _loadCategories() async {
    try {
      final data = await _categoryRepository.getAllCategories();
      if (!mounted) return;
      setState(() { _categories = data; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() { _amountController.dispose(); _noteController.dispose(); super.dispose(); }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(context: context, initialDate: _selectedDate,
      firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final date = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
    try {
      await _transactionRepository.insertTransaction(TransactionModel(
        categoryId: _selectedCategoryId!,
        amount: double.parse(_amountController.text.trim()),
        date: date,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      ));
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan transaksi: $e')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Tambah Transaksi')),
    body: _loading ? const Center(child: CircularProgressIndicator()) : Padding(
      padding: const EdgeInsets.all(16),
      child: _categories.isEmpty
        ? const Center(child: Text('Tambahkan kategori terlebih dahulu sebelum membuat transaksi.'))
        : Form(key: _formKey, child: ListView(children: [
          TextFormField(controller: _amountController, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Nominal', border: OutlineInputBorder(), prefixIcon: Icon(Icons.money)),
            validator: (v) { final n = double.tryParse(v ?? ''); return n == null || n <= 0 ? 'Masukkan nominal lebih dari 0' : null; }),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: _selectedCategoryId,
            decoration: const InputDecoration(labelText: 'Kategori', border: OutlineInputBorder()),
            items: _categories.map((c) => DropdownMenuItem(value: c.id,
              child: Text('${c.name} (${c.type == 'income' ? 'Pemasukan' : 'Pengeluaran'})'))).toList(),
            onChanged: (v) => setState(() => _selectedCategoryId = v),
            validator: (v) => v == null ? 'Kategori wajib dipilih' : null,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today),
            label: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}')),
          const SizedBox(height: 16),
          TextFormField(controller: _noteController, decoration: const InputDecoration(labelText: 'Catatan (Opsional)', border: OutlineInputBorder())),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Menyimpan...' : 'Simpan Transaksi')),
        ])),
    ),
  );
}
