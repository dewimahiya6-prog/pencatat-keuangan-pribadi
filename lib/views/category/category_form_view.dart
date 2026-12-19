import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/category.dart';
import '../../viewmodels/category_viewmodel.dart';

class CategoryFormView extends StatefulWidget {
  final Category? category;
  const CategoryFormView({super.key, this.category});

  @override
  State<CategoryFormView> createState() => _CategoryFormViewState();
}

class _CategoryFormViewState extends State<CategoryFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _selectedType;
  bool _saving = false;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedType = widget.category?.type ?? 'expense';
  }

  @override
  void dispose() { _nameController.dispose(); super.dispose(); }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final category = Category(
      id: widget.category?.id,
      name: _nameController.text.trim(),
      type: _selectedType,
      createdAt: widget.category?.createdAt ?? DateTime.now().toIso8601String(),
    );
    final vm = context.read<CategoryViewModel>();
    final success = _isEdit ? await vm.updateCategory(category) : await vm.addCategory(category);
    if (!mounted) return;
    setState(() => _saving = false);
    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan kategori. Periksa kembali data.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_isEdit ? 'Ubah Kategori' : 'Tambah Kategori')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nama Kategori', border: OutlineInputBorder()),
            validator: (v) => v == null || v.trim().isEmpty ? 'Nama kategori wajib diisi' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedType,
            decoration: const InputDecoration(labelText: 'Jenis Kategori', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'expense', child: Text('Pengeluaran')),
              DropdownMenuItem(value: 'income', child: Text('Pemasukan')),
            ],
            onChanged: (v) { if (v != null) setState(() => _selectedType = v); },
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saving ? null : _saveCategory,
            child: Text(_saving ? 'Menyimpan...' : (_isEdit ? 'Simpan Perubahan' : 'Simpan Kategori')),
          ),
        ]),
      ),
    ),
  );
}
