import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb; 
import 'package:sqflite/sqflite.dart';  
import 'package:provider/provider.dart';
import 'viewmodels/summary_viewmodel.dart';
import 'viewmodels/category_viewmodel.dart'; // TAMBAHKAN INI
import 'views/home/home_view.dart';
import 'viewmodels/transaction_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); 
  runApp(
    // Ganti ChangeNotifierProvider menjadi MultiProvider
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => SummaryViewModel()),
        ChangeNotifierProvider(create: (context) => CategoryViewModel()), 
        ChangeNotifierProvider(create: (context) => TransactionViewModel()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pencatat Keuangan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeView(), 
    );
  }
}