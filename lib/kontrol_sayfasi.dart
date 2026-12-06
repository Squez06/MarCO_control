// Ana ekran: parçaları (bağlantı çubuğu + butonlar) bir araya getirir.

import 'package:flutter/material.dart';

import 'ayarlar.dart';
import 'ros_baglanti.dart';
import 'widgets/baglanti_cubugu.dart';
import 'widgets/kontrol_butonu.dart';

class KontrolSayfasi extends StatefulWidget {
  const KontrolSayfasi({super.key});

  @override
  State<KontrolSayfasi> createState() => _KontrolSayfasiState();
}

class _KontrolSayfasiState extends State<KontrolSayfasi> {
  final _ros = RosBaglanti();
  final _ipKutusu = TextEditingController(text: Ayarlar.robotIp);
  String _sonKomut = 'Henüz komut yok';

  Future<void> _baglan() async {
    await _ros.baglan(_ipKutusu.text.trim(), koptu: () => setState(() {}));
    setState(() {}); // ışığı güncelle
  }

  // Komutu ekrana yaz ve robota hız olarak gönder
  void _komut(String ad, double ileri, double don) {
    setState(() => _sonKomut = ad);
    _ros.hareketGonder(ileri, don);
  }

  void _dur() => _komut('DUR', 0, 0);

  // DOLDUR 5: çatal komutları robota henüz gitmiyor, sadece ekrana yazıyor
  void _catal(String ad) => setState(() => _sonKomut = ad);

  @override
  void dispose() {
    _ros.kapat();
    _ipKutusu.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const h = Ayarlar.hiz;
    const d = Ayarlar.donus;

    return Scaffold(
      appBar: AppBar(title: const Text('MarCO Kontrol Paneli')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BaglantiCubugu(ipKutusu: _ipKutusu, bagli: _ros.bagli, baglan: _baglan),
            const SizedBox(height: 20),
            Text('Son komut: $_sonKomut', style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 30),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // SOL: yön tuşları
                Column(
                  children: [
                    KontrolButonu(ikon: Icons.arrow_upward, basinca: () => _komut('İLERİ', h, 0), birakinca: _dur),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        KontrolButonu(ikon: Icons.arrow_back, basinca: () => _komut('SOL', 0, d), birakinca: _dur),
                        KontrolButonu(ikon: Icons.stop, renk: Colors.red, basinca: _dur, birakinca: _dur),
                        KontrolButonu(ikon: Icons.arrow_forward, basinca: () => _komut('SAĞ', 0, -d), birakinca: _dur),
                      ],
                    ),
                    KontrolButonu(ikon: Icons.arrow_downward, basinca: () => _komut('GERİ', -h, 0), birakinca: _dur),
                  ],
                ),
                const SizedBox(width: 60),
                // SAĞ: çatal tuşları
                Column(
                  children: [
                    const Text('Çatal', style: TextStyle(fontSize: 18)),
                    KontrolButonu(ikon: Icons.keyboard_double_arrow_up, renk: Colors.blue, basinca: () => _catal('KALDIR'), birakinca: () => _catal('ÇATAL DUR')),
                    KontrolButonu(ikon: Icons.keyboard_double_arrow_down, renk: Colors.blue, basinca: () => _catal('İNDİR'), birakinca: () => _catal('ÇATAL DUR')),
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
