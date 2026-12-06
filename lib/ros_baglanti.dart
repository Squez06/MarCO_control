// Robotla konuşan kısım. Ekranla ilgili hiçbir şey yok, sadece bağlantı.

import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'ayarlar.dart';

class RosBaglanti {
  WebSocketChannel? _kanal; // rosbridge ile açık bağlantı
  bool bagli = false;

  // ws://IP:9090 adresine bağlanır. Başarılıysa true döner.
  Future<bool> baglan(String ip, {void Function()? koptu}) async {
    kapat();
    try {
      final kanal = WebSocketChannel.connect(
        Uri.parse('ws://$ip:${Ayarlar.port}'),
      );
      await kanal.ready; // bağlantı kurulamazsa burada hata atar

      // rosbridge'e "bu topic'e mesaj göndereceğim" diyoruz
      kanal.sink.add(
        jsonEncode({
          'op': 'advertise',
          'topic': Ayarlar.hareketTopic,
          'type': 'geometry_msgs/msg/Twist',
        }),
      );

      // bağlantı koparsa haber ver
      kanal.stream.listen(
        (_) {},
        onDone: () {
          bagli = false;
          koptu?.call();
        },
      );

      _kanal = kanal;
      bagli = true;
    } catch (e) {
      bagli = false;
    }
    return bagli;
  }

  // Hız mesajı (Twist) gönderir: ileri = m/s, don = rad/s
  void hareketGonder(double ileri, double don) {
    if (!bagli) return;
    _kanal!.sink.add(
      jsonEncode({
        'op': 'publish',
        'topic': Ayarlar.hareketTopic,
        'msg': {
          'linear': {'x': ileri, 'y': 0.0, 'z': 0.0},
          'angular': {'x': 0.0, 'y': 0.0, 'z': don},
        },
      }),
    );
  }

  void kapat() {
    _kanal?.sink.close();
    _kanal = null;
    bagli = false;
  }
}
