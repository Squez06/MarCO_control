// Üstteki satır: IP kutusu + Bağlan butonu + durum ışığı.

import 'package:flutter/material.dart';

class BaglantiCubugu extends StatelessWidget {
  final TextEditingController ipKutusu;
  final bool bagli;
  final VoidCallback baglan;

  const BaglantiCubugu({
    super.key,
    required this.ipKutusu,
    required this.bagli,
    required this.baglan,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 180,
          child: TextField(
            controller: ipKutusu,
            decoration: const InputDecoration(labelText: 'Robot IP'),
          ),
        ),
        const SizedBox(width: 10),
        ElevatedButton(onPressed: baglan, child: const Text('Bağlan')),
        const SizedBox(width: 10),
        Icon(Icons.circle, color: bagli ? Colors.green : Colors.red),
        Text(bagli ? ' Bağlı' : ' Bağlı değil'),
      ],
    );
  }
}
