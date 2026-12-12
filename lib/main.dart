import 'package:flutter/material.dart';
import 'views/transaction/transaction_form_view.dart'; // Import halaman form kita

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pencatat Keuangan',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // Kita langsung arahkan halaman utamanya ke Form Transaksi
      home: TransactionFormView(), 
    );
  }
}