import 'package:flutter/material.dart';
import 'package:pencatat_keuangan_pribadi/core/database/database_helper.dart';
// Sesuaikan import database helper kamu
// import '../../data/database_helper.dart'; 

class CategoryFormView extends StatefulWidget {
  final Map<String, dynamic>? category; // Null jika tambah, berisi data jika edit

  const CategoryFormView({super.key, this.category});

  @override
  State<CategoryFormView> createState() => _CategoryFormViewState();
}

class _CategoryFormViewState extends State<CategoryFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedType = 'income'; // Default value

  @override
  void initState() {
    super.initState();
    // Jika mode edit, isi form dengan data lama
    if (widget.category != null) {
      _nameController.text = widget.category!['name'];
      _selectedType = widget.category!['type'];
    }
  }

  Future<void> _saveCategory() async {
    if (_formKey.currentState!.validate()) {
      final db = await DatabaseHelper().database; // Sesuaikan dengan helper kamu
      
      final data = {
        'name': _nameController.text,
        'type': _selectedType,
      };

      try {
        if (widget.category == null) {
          // Mode Tambah
          await db.insert('categories', data);
        } else {
          // Mode Edit
          await db.update(
            'categories',
            data,
            where: 'id = ?',
            whereArgs: [widget.category!['id']],
          );
        }
        if (mounted) Navigator.pop(context, true); // Kembali dan kirim sinyal sukses
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyimpan: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category == null ? 'Tambah Kategori' : 'Edit Kategori'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kategori',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => value!.isEmpty ? 'Nama tidak boleh kosong' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Tipe',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'income', child: Text('Pemasukan (Income)')),
                  DropdownMenuItem(value: 'expense', child: Text('Pengeluaran (Expense)')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveCategory,
                  child: const Text('Simpan'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}