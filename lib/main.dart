import 'package:flutter/material.dart';
import 'screens/ana_sayfa.dart';
import 'database/veritabani.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Veritabani.database;

  print('Veri tabanı başarıyla oluşturuldu.');

  runApp(const UniFlow());
}

class UniFlow extends StatelessWidget {
  const UniFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
        ),
        useMaterial3: true,
      ),
      home: const AnaSayfa(),
    );
  }
}