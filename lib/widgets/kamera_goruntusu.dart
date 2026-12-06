// Robot kamerası: web_video_server'ın MJPEG yayınını gösterir.
// Chrome'daki <img> etiketi MJPEG yayınını kendisi oynatır,
// biz sadece ona yayının adresini veriyoruz.

import 'dart:js_interop'; // Dart fonksiyonunu tarayıcıya vermek için (.toJS)

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web; // tarayıcının <img> etiketi

class KameraGoruntusu extends StatefulWidget {
  // Yayın adresi. null = kamera kapalı (robota bağlı değil ya da ayar boş)
  final String? adres;

  const KameraGoruntusu({super.key, required this.adres});

  @override
  State<KameraGoruntusu> createState() => _KameraGoruntusuState();
}

class _KameraGoruntusuState extends State<KameraGoruntusu> {
  bool _hata = false; // görüntü yüklenemedi mi?

  @override
  void didUpdateWidget(covariant KameraGoruntusu eski) {
    super.didUpdateWidget(eski);
    // Adres değiştiyse (yeni IP / yeniden bağlanma) hatayı unut, tekrar dene
    if (eski.adres != widget.adres) _hata = false;
  }

  @override
  Widget build(BuildContext context) {
    final adres = widget.adres;
    Widget icerik;

    if (adres == null) {
      icerik = _yazi('Kamera bağlı değil');
    } else if (_hata) {
      icerik = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _yazi('Kamera görüntüsü alınamadı'),
          TextButton(
            onPressed: () => setState(() => _hata = false),
            child: const Text('Tekrar dene'),
          ),
        ],
      );
    } else {
      // Sayfaya gerçek bir <img src="adres"> etiketi koyar
      icerik = HtmlElementView.fromTagName(
        key: ValueKey(adres),
        tagName: 'img',
        onElementCreated: (Object eleman) {
          final img = eleman as web.HTMLImageElement;
          img.src = adres;
          img.style.width = '100%';
          img.style.height = '100%';
          img.style.objectFit = 'contain'; // oranı bozmadan sığdır
          // Yayın açılamazsa (yanlış IP/topic, sunucu kapalı) hata göster
          img.addEventListener(
            'error',
            ((web.Event _) {
              if (mounted) setState(() => _hata = true);
            }).toJS,
          );
        },
      );
    }

    return Container(
      width: 480,
      height: 360,
      color: Colors.black,
      alignment: Alignment.center,
      child: icerik,
    );
  }

  Widget _yazi(String metin) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.videocam_off, color: Colors.grey, size: 48),
          Text(metin, style: const TextStyle(color: Colors.grey)),
        ],
      );
}
