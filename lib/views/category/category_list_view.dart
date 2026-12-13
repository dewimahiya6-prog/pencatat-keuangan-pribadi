import 'package:flutter/material.dart';
import 'package:pencatat_keuangan_pribadi/core/database/database_helper.dart';
import 'package:sqflite_common/sqlite_api.dart';
// Sesuaikan import database helper kamu
// import '../../data/database_helper.dart';
import 'category_form_view.dart';

class CategoryListView extends StatefulWidget {
  const CategoryListView({super.key});

  @override
  State<CategoryListView> createState() => _CategoryListViewState();
}

class _CategoryListViewState extends State<CategoryListView> {
  List<Map<String, dynamic>> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    setState(() => _isLoading = true);
    final db = await DatabaseHelper().database;
    final result = await db.query('categories');
    setState(() {
      _categories = result;
      _isLoading = false;
    });
  }

  // --- FITUR WAJIB: HAPUS DENGAN TRY-CATCH ---
  Future<void> _deleteCategory(int id) async {
    final db = DatabaseHelper().database;
    try {
      await db.delete('categories', where: 'id = ?', whereArgs: [id]);
      _fetchCategories(); // Refresh list jika sukses
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kategori berhasil dihapus')),
        );
      }
    } catch (e) {
      // Tangkap error dari ON DELETE RESTRICT
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Gagal Menghapus'),
            content: const Text('Kategori ini tidak bisa dihapus karena masih digunakan pada tabel transaksi.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              )
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Kategori')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                return ListTile(
                  title: Text(cat['name']),
                  subtitle: Text(cat['type'].toString().toUpperCase()),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () async {
                          // Buka form edit
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CategoryFormView(category: cat),
                            ),
                          );
                          if (result == true) _fetchCategories(); // Refresh jika ada perubahan
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          // Panggil fungsi hapus
                          _deleteCategory(cat['id']);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          // Buka form tambah
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CategoryFormView()),
          );
          if (result == true) _fetchCategories(); // Refresh jika sukses tambah
        },
      ),
    );
  }
}

extension on Future<Database> {
  Future<void> delete(String s, {required String where, required List<int> whereArgs}) async {}
}