import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/category.dart';
import '../../viewmodels/category_viewmodel.dart';
import 'category_form_view.dart';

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
      if (mounted) context.read<CategoryViewModel>().fetchCategories();
    });
  }

  Future<void> _openForm([Category? category]) async {
    final result = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => CategoryFormView(category: category),
    ));
    if (result == true && mounted) context.read<CategoryViewModel>().fetchCategories();
  }

  Future<void> _delete(Category category) async {
    final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Hapus kategori?'),
      content: Text('Kategori "${category.name}" akan dihapus.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
      ],
    ));
    if (confirm != true || !mounted) return;
    final success = await context.read<CategoryViewModel>().deleteCategory(category.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
      success ? 'Kategori berhasil dihapus' : 'Kategori tidak dapat dihapus karena sudah digunakan transaksi',
    )));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Daftar Kategori')),
    body: Consumer<CategoryViewModel>(builder: (context, vm, _) {
      if (vm.isLoading) return const Center(child: CircularProgressIndicator());
      if (vm.categories.isEmpty) return const Center(child: Text('Belum ada kategori.'));
      return ListView.builder(
        itemCount: vm.categories.length,
        itemBuilder: (context, index) {
          final c = vm.categories[index];
          final income = c.type == 'income';
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(income ? Icons.arrow_downward : Icons.arrow_upward,
                  color: income ? Colors.green : Colors.red),
              ),
              title: Text(c.name),
              subtitle: Text(income ? 'Pemasukan' : 'Pengeluaran'),
              onTap: () => _openForm(c),
              trailing: PopupMenuButton<String>(
                onSelected: (v) { if (v == 'edit') _openForm(c); if (v == 'delete') _delete(c); },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Ubah')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          );
        },
      );
    }),
    floatingActionButton: FloatingActionButton(
      onPressed: () => _openForm(),
      child: const Icon(Icons.add),
    ),
  );
}
