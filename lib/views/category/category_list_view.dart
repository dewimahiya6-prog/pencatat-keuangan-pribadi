import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/category.dart';
import '../../viewmodels/category_viewmodel.dart';
import 'category_form_view.dart'; // <-- TAMBAHKAN IMPORT INI

class CategoryListView extends StatefulWidget {
  const CategoryListView({super.key});

  @override
  State<CategoryListView> createState() => _CategoryListViewState();
}

class _CategoryListViewState extends State<CategoryListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CategoryViewModel>(context, listen: false).fetchCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Kategori'),
      ),
      body: Consumer<CategoryViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.categories.isEmpty) {
            return const Center(child: Text('Belum ada data kategori.'));
          }

          return ListView.builder(
            itemCount: viewModel.categories.length,
            itemBuilder: (context, index) {
              final category = viewModel.categories[index];
              return ListTile(
                leading: Icon(
                  category.type == 'income' ? Icons.arrow_downward : Icons.arrow_upward,
                  color: category.type == 'income' ? Colors.green : Colors.red,
                ),
                title: Text(category.name),
                subtitle: Text(category.type),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navigasi ke form dan tunggu hasilnya
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CategoryFormView()),
          );

          // Jika form mengembalikan nilai true (berhasil simpan), refresh data
          if (result == true && mounted) {
            Provider.of<CategoryViewModel>(context, listen: false).fetchCategories();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}