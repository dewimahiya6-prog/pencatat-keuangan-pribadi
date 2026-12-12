import 'package:flutter/material.dart';
import 'transaction_form_view.dart'; // Biar bisa pindah ke halaman form

class TransactionListView extends StatefulWidget {
  @override
  _TransactionListViewState createState() => _TransactionListViewState();
}

class _TransactionListViewState extends State<TransactionListView> {
  // Variabel buat nyimpen pilihan filter
  String _selectedMonth = 'Semua Bulan';
  String _selectedType = 'Semua Jenis';

  final List<String> months = ['Semua Bulan', 'Januari', 'Februari', 'Maret', 'April', 'Mei'];
  final List<String> types = ['Semua Jenis', 'Pemasukan', 'Pengeluaran'];

  // Data dummy (Palsu) buat ngetes tampilan dulu
  final List<Map<String, dynamic>> dummyTransactions = [
    {'id': 1, 'amount': 50000, 'note': 'Beli Makan Siang', 'date': '2026-12-12', 'type': 'Pengeluaran'},
    {'id': 2, 'amount': 150000, 'note': 'Uang Bulanan', 'date': '2026-12-10', 'type': 'Pemasukan'},
    {'id': 3, 'amount': 25000, 'note': 'Naik Ojek', 'date': '2026-12-11', 'type': 'Pengeluaran'},
  ];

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
          // --- BAGIAN FILTER (Sesuai Tugas) ---
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                // Dropdown Bulan
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedMonth,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: months.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedMonth = val!;
                      });
                    },
                  ),
                ),
                SizedBox(width: 10),
                // Dropdown Jenis
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    items: types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedType = val!;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          // --- BAGIAN LIST TRANSAKSI ---
          Expanded(
            child: dummyTransactions.isEmpty
                ? Center(child: Text('Belum ada transaksi.'))
                : ListView.builder(
                    itemCount: dummyTransactions.length,
                    itemBuilder: (context, index) {
                      final trx = dummyTransactions[index];
                      bool isPemasukan = trx['type'] == 'Pemasukan';
                      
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
                          title: Text(trx['note'], style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(trx['date']),
                          trailing: Text(
                            'Rp ${trx['amount']}',
                            style: TextStyle(
                              color: isPemasukan ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      
      // Tombol Tambah Transaksi (Floating Action Button)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        onPressed: () {
          // Pindah ke halaman form
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TransactionFormView()),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}