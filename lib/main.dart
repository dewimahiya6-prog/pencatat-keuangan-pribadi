import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // Tambahkan ini
import 'viewmodels/summary_viewmodel.dart'; // Sesuaikan path jika perlu
import 'views/home/home_view.dart'; // Sesuaikan path jika perlu

void main() {
  runApp(
    // 1. Bungkus aplikasi dengan ChangeNotifierProvider
    ChangeNotifierProvider(
      create: (context) => SummaryViewModel(),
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
      // 2. Jadikan HomeView sebagai halaman pertama
      home: const HomeView(), 
    );
  }
}