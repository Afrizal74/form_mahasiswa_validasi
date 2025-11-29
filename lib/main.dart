import 'package:flutter/material.dart';
import 'screens/form_page.dart'; // Import halaman form yang dipisah

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Validasi Mahasiswa',
      debugShowCheckedModeBanner: false, // Menghilangkan banner debug
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // Memanggil halaman form dari file terpisah
      home: const HalamanFormMahasiswa(),
    );
  }
}
