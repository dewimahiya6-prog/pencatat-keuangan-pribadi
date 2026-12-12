import 'package:flutter/material.dart';
import 'views/transaction/transaction_list_view.dart'; 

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
      home: TransactionListView(), 
    );
  }
}