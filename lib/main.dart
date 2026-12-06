// Uygulamanın başladığı yer. Burada sadece tema ve açılış sayfası var.

import 'package:flutter/material.dart';

import 'kontrol_sayfasi.dart';

void main() {
  runApp(const MarcoApp());
}

class MarcoApp extends StatelessWidget {
  const MarcoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MarCO Kontrol',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.orange),
      home: const KontrolSayfasi(),
    );
  }
}
