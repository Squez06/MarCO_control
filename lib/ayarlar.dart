// Robota özel ayarlar. Robot hazır olunca SADECE bu dosyayı doldur.

class Ayarlar {
  // DOLDUR 1: robotun IP adresi (örn. 192.168.1.50)
  static const String robotIp = '';

  // rosbridge portu (genelde 9090, değiştirmeye gerek yok)
  static const int port = 9090;

  // DOLDUR 2: hareket komutlarının gideceği topic (örn. /cmd_vel_manual)
  static const String hareketTopic = '';

  // DOLDUR 3: ileri/geri hızı (m/s)
  static const double hiz = 0.0;

  // DOLDUR 4: dönme hızı (rad/s)
  static const double donus = 0.0;

  // Basılı tutarken komutun kaç ms'de bir tekrar gideceği (100 ms = saniyede 10)
  static const int tekrarMs = 100;

  // DOLDUR 5: çatal (lift) topic'i, robotta hazır olunca
  static const String catalTopic = '';
}
