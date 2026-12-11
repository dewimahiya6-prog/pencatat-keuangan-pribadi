import 'package:flutter/material.dart';

class TransactionFormView extends StatefulWidget {
  @override
  // Perhatikan: ada garis bawah (_) di depan TransactionFormViewState
  _TransactionFormViewState createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<TransactionFormView> {
  // 1. Variabel yang dibutuhkan
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tambah Transaksi'),
        backgroundColor: Colors.blue, 
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, // 2. Aktifin form key
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 3. Input Nominal (Amount)
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nominal',
                  hintText: 'Masukkan nominal (contoh: 50000)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.money), 
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nominal tidak boleh kosong';
                  }
                  
                  // --- LOGIC VALIDASI WAJIB DARI TUGAS ---
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Nominal harus lebih dari 0'; // Pesan error merah
                  }
                  return null; // Kalau aman, lolos
                },
              ),
              SizedBox(height: 24), 
              
              // 4. Tombol Simpan
              ElevatedButton(
                onPressed: () {
                  // Cek apakah semua inputan udah bener
                  if (_formKey.currentState!.validate()) {
                    // Kalau bener, munculin notifikasi sukses
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Mantap! Nominal Valid dan siap disimpan.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Simpan Transaksi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}