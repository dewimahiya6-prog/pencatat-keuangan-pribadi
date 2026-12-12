import 'package:flutter/material.dart';

class TransactionFormView extends StatefulWidget {
  @override
  _TransactionFormViewState createState() => _TransactionFormViewState();
}

class _TransactionFormViewState extends State<TransactionFormView> {
  // 1. Variabel yang dibutuhkan
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  // Variabel untuk nampung pilihan kategori dan tanggal
  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  // Dummy data kategori (Nanti bisa diganti ambil dari database)
  final List<Map<String, dynamic>> categories = [
    {'id': 1, 'name': 'Makanan'},
    {'id': 2, 'name': 'Transportasi'},
    {'id': 3, 'name': 'Gaji'},
    {'id': 4, 'name': 'Belanja'},
  ];

  // Jangan lupa hapus controller kalau halaman ditutup (biar hemat memori)
  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // Fungsi buat munculin kalender pilih tanggal
  Future<void> _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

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
          // Pakai ListView biar bisa discroll kalau keyboard muncul
          child: ListView( 
            children: [
              // 3. Input Nominal (Amount) + VALIDASI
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
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Nominal harus lebih dari 0'; // Pesan error merah
                  }
                  return null; 
                },
              ),
              SizedBox(height: 16), 

              // 4. Dropdown Pilih Kategori
              DropdownButtonFormField<int>(
                decoration: InputDecoration(
                  labelText: 'Kategori',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                value: _selectedCategoryId,
                hint: Text('Pilih Kategori'),
                items: categories.map((category) {
                  return DropdownMenuItem<int>(
                    value: category['id'],
                    child: Text(category['name']),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategoryId = value;
                  });
                },
                validator: (value) => value == null ? 'Kategori wajib dipilih' : null,
              ),
              SizedBox(height: 16),

              // 5. Pilih Tanggal
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Tanggal',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    // Format Tanggal: YYYY-MM-DD
                    '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
              SizedBox(height: 16),

              // 6. Input Catatan (Note)
              TextFormField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  hintText: 'Misal: Beli makan siang',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
              ),
              SizedBox(height: 24), 
              
              // 7. Tombol Simpan
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // --- LOGIC SIMPAN (Sementara di-print dulu) ---
                    print('=== DATA MAU DISIMPAN ===');
                    print('Kategori ID : $_selectedCategoryId');
                    print('Nominal     : ${_amountController.text}');
                    print('Tanggal     : ${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}');
                    print('Catatan     : ${_noteController.text}');

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Data Valid! Siap masuk database.'),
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