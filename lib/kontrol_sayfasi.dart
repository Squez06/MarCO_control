// Ana ekran: parçaları (bağlantı çubuğu + butonlar) bir araya getirir.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // klavye tuşları için

import 'ayarlar.dart';
import 'ros_baglanti.dart';
import 'widgets/baglanti_cubugu.dart';
import 'widgets/kamera_goruntusu.dart';
import 'widgets/kontrol_butonu.dart';

class KontrolSayfasi extends StatefulWidget {
  const KontrolSayfasi({super.key});

  @override
  State<KontrolSayfasi> createState() => _KontrolSayfasiState();
}

class _KontrolSayfasiState extends State<KontrolSayfasi> {
  final _ros = RosBaglanti();
  final _ipKutusu = TextEditingController(text: Ayarlar.robotIp);
  String _hareket = 'DUR'; // ekranda gösterilen hareket
  String _catalDurum = 'DUR'; // ekranda gösterilen çatal durumu
  Timer? _tekrar; // basılı tutarken komutu tekrar tekrar gönderen saat
  LogicalKeyboardKey? _basiliTus; // şu an basılı olan yön tuşu
  late final AppLifecycleListener _yasam;

  @override
  void initState() {
    super.initState();
    // Klavyeyi tüm uygulama için dinle (hangi şeye tıklanmış olursa olsun)
    HardwareKeyboard.instance.addHandler(_tus);
    // Güvenlik: Chrome sekmesi/pencere odağı kaybederse robotu durdur
    _yasam = AppLifecycleListener(onInactive: _guvenliDur, onHide: _guvenliDur);
  }

  void _guvenliDur() {
    if (_tekrar != null) _dur();
  }

  // Klavye: ok tuşları = sür, Boşluk = DUR, W/S = çatal kaldır/indir
  bool _tus(KeyEvent olay) {
    // IP kutusuna yazı yazılıyorsa klavyeyi robota gönderme
    final odak = FocusManager.instance.primaryFocus?.context;
    if (odak?.findAncestorWidgetOfExactType<EditableText>() != null) return false;

    final tus = olay.logicalKey;
    const h = Ayarlar.hiz;
    const d = Ayarlar.donus;

    if (olay is KeyDownEvent) {
      if (tus == LogicalKeyboardKey.arrowUp) {
        _basiliTus = tus;
        _komut('İLERİ', h, 0);
      } else if (tus == LogicalKeyboardKey.arrowDown) {
        _basiliTus = tus;
        _komut('GERİ', -h, 0);
      } else if (tus == LogicalKeyboardKey.arrowLeft) {
        _basiliTus = tus;
        _komut('SOL', 0, d);
      } else if (tus == LogicalKeyboardKey.arrowRight) {
        _basiliTus = tus;
        _komut('SAĞ', 0, -d);
      } else if (tus == LogicalKeyboardKey.space) {
        _basiliTus = null;
        _dur();
      } else if (tus == LogicalKeyboardKey.keyW) {
        _catal('KALDIR');
      } else if (tus == LogicalKeyboardKey.keyS) {
        _catal('İNDİR');
      } else {
        return false; // başka tuş: bizi ilgilendirmiyor
      }
      return true; // tuşu biz kullandık (Chrome sayfayı kaydırmasın)
    }

    if (olay is KeyUpEvent) {
      // Sadece en son basılan yön tuşu bırakılınca dur
      if (tus == _basiliTus) {
        _basiliTus = null;
        _dur();
        return true;
      }
      if (tus == LogicalKeyboardKey.keyW || tus == LogicalKeyboardKey.keyS) {
        _catal('DUR');
        return true;
      }
    }
    // KeyRepeatEvent (basılı tutunca gelen tekrarlar): yok say,
    // tekrarı zaten bizim Timer yapıyor.
    return olay is KeyRepeatEvent && tus == _basiliTus;
  }

  Future<void> _baglan() async {
    FocusManager.instance.primaryFocus?.unfocus(); // IP kutusundan çık, klavye robota geçsin
    await _ros.baglan(_ipKutusu.text.trim(), koptu: () {
      _tekrar?.cancel(); // bağlantı koptu: göndermeyi bırak
      setState(() {});
    });
    setState(() {}); // ışığı güncelle
  }

  // Butona basınca: komutu hemen gönder, sonra basılı kaldıkça her
  // Ayarlar.tekrarMs (100 ms) aralıkla tekrar gönder. Robot bu mesajlar
  // gelmezse (bağlantı koparsa) kendi kendine durabilir.
  void _komut(String ad, double ileri, double don) {
    _tekrar?.cancel(); // önceki tekrar varsa durdur
    setState(() => _hareket = ad);
    _ros.hareketGonder(ileri, don);
    _tekrar = Timer.periodic(
      const Duration(milliseconds: Ayarlar.tekrarMs),
      (_) => _ros.hareketGonder(ileri, don),
    );
  }

  // Bırakınca: tekrarı durdur ve bir kez sıfır hız gönder
  void _dur() {
    _tekrar?.cancel();
    _tekrar = null;
    setState(() => _hareket = 'DUR');
    _ros.hareketGonder(0, 0);
  }

  // Kamera yayınının adresi. Robota bağlı değilsek ya da topic boşsa null
  // (o zaman ekranda "Kamera bağlı değil" yazar).
  String? get _kameraAdresi {
    final ip = _ipKutusu.text.trim();
    if (!_ros.bagli || ip.isEmpty || Ayarlar.kameraTopic.isEmpty) return null;
    return 'http://$ip:${Ayarlar.kameraPort}/stream?topic=${Ayarlar.kameraTopic}';
  }

  // DOLDUR 5: çatal komutları robota henüz gitmiyor, sadece ekrana yazıyor
  void _catal(String ad) => setState(() => _catalDurum = ad);

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_tus);
    _yasam.dispose();
    _tekrar?.cancel();
    _ros.hareketGonder(0, 0); // ekran kapanırken robotu durdur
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
      // Boş yere tıklayınca IP kutusundan çık, klavye robota geçsin
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // SOLDA: robot kamerası
            KameraGoruntusu(adres: _kameraAdresi),
            const SizedBox(width: 40),
            // SAĞDA: bağlantı + kontroller
            Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BaglantiCubugu(ipKutusu: _ipKutusu, bagli: _ros.bagli, baglan: _baglan),
            const SizedBox(height: 20),
            Text('Hareket: $_hareket', style: const TextStyle(fontSize: 22)),
            Text('Çatal: $_catalDurum', style: const TextStyle(fontSize: 22)),
            const Text('Klavye: ok tuşları = sür, Boşluk = DUR, W/S = çatal',
                style: TextStyle(color: Colors.grey)),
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
                    KontrolButonu(ikon: Icons.keyboard_double_arrow_up, renk: Colors.blue, basinca: () => _catal('KALDIR'), birakinca: () => _catal('DUR')),
                    KontrolButonu(ikon: Icons.keyboard_double_arrow_down, renk: Colors.blue, basinca: () => _catal('İNDİR'), birakinca: () => _catal('DUR')),
                  ],
                ),
              ],
            ),
          ],
        ),
          ],
        ),
      ),
      ),
    );
  }
}
