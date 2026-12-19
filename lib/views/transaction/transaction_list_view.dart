import 'package:flutter/material.dart';
import 'transaction_form_view.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

class TransactionListView extends StatefulWidget {
  @override
  _TransactionListViewState createState() => _TransactionListViewState();
}

class _TransactionListViewState extends State<TransactionListView> {
  String _selectedMonth = 'Semua Bulan';
  String _selectedType = 'Semua Jenis';

  final List<String> months = ['Semua Bulan', 'Januari', 'Februari', 'Maret', 'April', 'Mei'];
  final List<String> types = ['Semua Jenis', 'Pemasukan', 'Pengeluaran'];

  final _transactionRepository = TransactionRepository();
  late Future<List<TransactionModel>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _refreshList();
  }

  void _refreshList() {
    setState(() {
      _transactionsFuture = _transactionRepository.getAllTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daftar Transaksi'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // --- FILTER ---
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedMonth,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: months.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (val) => setState(() => _selectedMonth = val!),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (val) => setState(() => _selectedType = val!),
                  ),
                ),
              ],
            ),
          ),

          // --- LIST DARI DATABASE ---
          Expanded(
            child: FutureBuilder<List<TransactionModel>>(
              future: _transactionsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(child: Text('Belum ada transaksi. Yuk tambah!'));
                }

                final transactions = snapshot.data!;
                return ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final trx = transactions[index];
                    
                    // Sementara karena model belum ada 'type', kita tebak dari nominalnya (opsional)
                    bool isPemasukan = trx.categoryType == 'income'; 
                    
                    return Card(
                      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isPemasukan ? Colors.green[100] : Colors.red[100],
                          child: Icon(
                            isPemasukan ? Icons.arrow_downward : Icons.arrow_upward,
                            color: isPemasukan ? Colors.green : Colors.red,
                          ),
                        ),
                        title: Text(trx.categoryName ?? trx.note ?? 'Tanpa Catatan', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${trx.date} • ${trx.note ?? 'Tanpa Catatan'}'),
                        trailing: Text(
                          'Rp ${trx.amount}',
                          style: TextStyle(
                            color: isPemasukan ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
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
      
      // --- TOMBOL TAMBAH ---
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        onPressed: () async {
          // Tunggu sampai user selesai nambah data
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TransactionFormView()),
          );
          // Begitu balik dari form, refresh datanya!
          _refreshList();
        },
        child: Icon(Icons.add),
      ),
    );
  }
}