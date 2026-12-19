import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/summary_viewmodel.dart';
import '../category/category_list_view.dart'; 
import '../transaction/transaction_list_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    // Panggil fungsi hitung saat halaman pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SummaryViewModel>(context, listen: false).hitungRingkasan();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<SummaryViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan Keuangan'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSummaryCard('Total Pemasukan', vm.totalPemasukan, Colors.green),
                  const SizedBox(height: 12),
                  _buildSummaryCard('Total Pengeluaran', vm.totalPengeluaran, Colors.red),
                  const SizedBox(height: 12),
                  _buildSummaryCard('Saldo', vm.saldo, Colors.blue),
                  const SizedBox(height: 30),
                  
                  // Tombol Navigasi ke Kategori (SUDAH DIPERBAIKI)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CategoryListView()),
                      );
                    },
                    icon: const Icon(Icons.category),
                    label: const Text('Lihat Kategori'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                  const SizedBox(height: 12),
                  
                  // Tombol Navigasi ke Transaksi (SUDAH DIPERBAIKI)
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) =>  const TransactionListView()),
                      );
                    },
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('Lihat Transaksi'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ],
              ),
            ),
    );
  }

  // Widget bantuan untuk membuat kotak ringkasan
  Widget _buildSummaryCard(String title, double amount, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 8),
            Text(
              'Rp ${amount.toStringAsFixed(0)}', // Format tanpa desimal
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color),
            ),
          ],
        ),
      ),
    );
  }
}