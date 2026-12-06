// Basılı tutunca komut, bırakınca durdurma gönderen kare buton.

import 'package:flutter/material.dart';

class KontrolButonu extends StatelessWidget {
  final IconData ikon;
  final Color renk;
  final VoidCallback basinca;
  final VoidCallback birakinca;

  const KontrolButonu({
    super.key,
    required this.ikon,
    required this.basinca,
    required this.birakinca,
    this.renk = Colors.orange,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Listener(
        onPointerDown: (_) => basinca(), // bastı
        onPointerUp: (_) => birakinca(), // bıraktı
        onPointerCancel: (_) => birakinca(), // iptal oldu
        child: Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: renk,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(ikon, size: 40, color: Colors.white),
        ),
      ),
    );
  }
}
