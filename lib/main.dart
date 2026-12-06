import 'package:flutter/material.dart';

// Uygulamanın başladığı yer
void main() {
  runApp(const MarcoApp());
}

// Uygulamanın genel ayarları (tema, başlık, açılış sayfası)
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

// Kontrol ekranı. "Stateful" çünkü ekrandaki yazı değişecek.
class KontrolSayfasi extends StatefulWidget {
  const KontrolSayfasi({super.key});

  @override
  State<KontrolSayfasi> createState() => _KontrolSayfasiState();
}

class _KontrolSayfasiState extends State<KontrolSayfasi> {
  // Ekranda gösterdiğimiz bilgi (state = durum)
  String _sonKomut = 'Henüz komut yok';

  // Bir butona basılınca çalışır
  void _komutGonder(String komut) {
    setState(() {
      _sonKomut = komut; // durumu değiştir, Flutter ekranı yeniden çizer
    });
    debugPrint('Komut: $komut'); // terminale de yaz
  }

  // Tekrar tekrar kullandığımız kare buton
  // Basılı tutulunca komut, bırakılınca durdurma gönderen buton
  Widget _buton(
    IconData ikon,
    String komut, {
    Color renk = Colors.orange,
    String birakinca = 'DUR',
  }) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Listener(
        onPointerDown: (_) => _komutGonder(komut), // parmak/fare bastı
        onPointerUp: (_) => _komutGonder(birakinca), // bıraktı
        onPointerCancel: (_) => _komutGonder(birakinca), // kaydı/iptal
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MarCO Kontrol Paneli')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Son komut: $_sonKomut', style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 30),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // SOL TARAF: yön tuşları
                Column(
                  children: [
                    _buton(Icons.arrow_upward, 'İLERİ'),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buton(Icons.arrow_back, 'SOL'),
                        _buton(Icons.stop, 'DUR', renk: Colors.red),
                        _buton(Icons.arrow_forward, 'SAĞ'),
                      ],
                    ),
                    _buton(Icons.arrow_downward, 'GERİ'),
                  ],
                ),
                const SizedBox(width: 60),
                // SAĞ TARAF: çatal (lift) tuşları
                Column(
                  children: [
                    const Text('Çatal', style: TextStyle(fontSize: 18)),
                    _buton(
                      Icons.keyboard_double_arrow_up,
                      'KALDIR',
                      renk: Colors.blue,
                      birakinca: 'ÇATAL DUR',
                    ),
                    _buton(
                      Icons.keyboard_double_arrow_down,
                      'İNDİR',
                      renk: Colors.blue,
                      birakinca: 'ÇATAL DUR',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
