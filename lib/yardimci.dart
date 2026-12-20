// Tarih, saat ve akıllı randevu hesapları (veri kaydetmez, sadece hesaplar)

const gunAdlari = ['Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi'];
const kisaGunAdlari = ['Paz', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt'];
const ayAdlari = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

// Tarihler "YYYY-AA-GG", saatler "SS:DD" metni olarak tutulur
String ikiHane(int sayi) => sayi < 10 ? '0$sayi' : '$sayi';

String tarihAnahtari(DateTime d) => '${d.year}-${ikiHane(d.month)}-${ikiHane(d.day)}';

DateTime tarihCoz(String anahtar) {
  final p = anahtar.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

String bugunAnahtari() => tarihAnahtari(DateTime.now());

String gunEkle(String anahtar, int gun) {
  final d = tarihCoz(anahtar);
  return tarihAnahtari(DateTime(d.year, d.month, d.day + gun));
}

List<String> sonrakiGunler(int adet) {
  final bugun = bugunAnahtari();
  final liste = <String>[];
  for (int i = 0; i < adet; i++) {
    liste.add(gunEkle(bugun, i));
  }
  return liste;
}

// "09:30" -> 570
int saatiDakikaya(String saat) {
  final p = saat.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

// 570 -> "09:30"
String dakikayiSaate(int dakika) => '${ikiHane(dakika ~/ 60)}:${ikiHane(dakika % 60)}';

// 0 = Pazar ... 6 = Cumartesi
int haftaGunu(String anahtar) => tarihCoz(anahtar).weekday % 7;

String gunAdi(int gun) => gunAdlari[gun];

String kisaGunAdi(String anahtar) => kisaGunAdlari[haftaGunu(anahtar)];

String tarihUzun(String anahtar) {
  final d = tarihCoz(anahtar);
  return '${d.day} ${ayAdlari[d.month - 1]} ${d.year}, ${gunAdlari[d.weekday % 7]}';
}

String tarihKisa(String anahtar) {
  final d = tarihCoz(anahtar);
  return '${d.day} ${ayAdlari[d.month - 1].substring(0, 3)}';
}

int suAnkiDakika() {
  final simdi = DateTime.now();
  return simdi.hour * 60 + simdi.minute;
}

// ---------- AKILLI RANDEVU SİSTEMİ ----------

const int slotAdimi = 30; // saatler 30 dakika arayla listelenir

// İki zaman aralığı çakışıyor mu? (10:00-10:30 ile 10:30-11:00 çakışmaz)
bool aralikCakisiyor(int aBas, int aSon, int bBas, int bSon) {
  return aBas < bSon && bBas < aSon;
}

// Bir çalışanın o günkü iptal edilmemiş randevuları
List<Map<String, dynamic>> calisanRandevulari(List<Map<String, dynamic>> randevular, String calisanId, String tarih) {
  return randevular
      .where((r) => r['employeeId'] == calisanId && r['date'] == tarih && r['status'] != 'cancelled')
      .toList();
}

// Yeni randevu aynı çalışanın başka randevusuyla çakışıyor mu?
bool carpismaVarMi(Map<String, dynamic> yeni, List<Map<String, dynamic>> randevular) {
  final yeniBas = saatiDakikaya(yeni['startTime'] as String);
  final yeniSon = saatiDakikaya(yeni['endTime'] as String);
  final ayniGun = calisanRandevulari(randevular, yeni['employeeId'] as String, yeni['date'] as String);
  for (final r in ayniGun) {
    if (r['id'] == yeni['id']) continue;
    if (aralikCakisiyor(yeniBas, yeniSon, saatiDakikaya(r['startTime'] as String), saatiDakikaya(r['endTime'] as String))) {
      return true;
    }
  }
  return false;
}

// İşletme o gün açık mı?
bool isletmeAcikMi(Map<String, dynamic> calismaSaatleri, String tarih) {
  final gunler = (calismaSaatleri['days'] as List).map((g) => g as int).toList();
  return gunler.contains(haftaGunu(tarih));
}

// Seçilen gün için bütün saatler. Her eleman: {time, available, reason}
// reason: '' (boş), 'full' (dolu), 'past' (geçmiş)
List<Map<String, dynamic>> saatleriListele({
  required Map<String, dynamic> calismaSaatleri,
  required int hizmetSuresi,
  required String calisanId,
  required String tarih,
  required List<Map<String, dynamic>> randevular,
}) {
  if (!isletmeAcikMi(calismaSaatleri, tarih)) return [];

  final acilis = saatiDakikaya(calismaSaatleri['start'] as String);
  final kapanis = saatiDakikaya(calismaSaatleri['end'] as String);
  final dolular = calisanRandevulari(randevular, calisanId, tarih);
  final bugun = bugunAnahtari();
  final suAn = suAnkiDakika();
  final saatler = <Map<String, dynamic>>[];

  for (int bas = acilis; bas + hizmetSuresi <= kapanis; bas += slotAdimi) {
    final son = bas + hizmetSuresi;
    String neden = '';
    if (tarih == bugun && bas <= suAn) {
      neden = 'past';
    } else {
      bool dolu = false;
      for (final r in dolular) {
        if (aralikCakisiyor(bas, son, saatiDakikaya(r['startTime'] as String), saatiDakikaya(r['endTime'] as String))) {
          dolu = true;
        }
      }
      if (dolu) neden = 'full';
    }
    saatler.add({'time': dakikayiSaate(bas), 'available': neden == '', 'reason': neden});
  }
  return saatler;
}

List<String> bosSaatler(List<Map<String, dynamic>> saatler) {
  return saatler.where((s) => s['available'] == true).map((s) => s['time'] as String).toList();
}

// İstenen saat doluysa en yakın boş saatleri önerir
List<String> alternatifSaatler(List<String> bos, String istenen, [int adet = 3]) {
  final hedef = saatiDakikaya(istenen);
  final sirali = [...bos];
  sirali.sort((a, b) => (saatiDakikaya(a) - hedef).abs().compareTo((saatiDakikaya(b) - hedef).abs()));
  final secilen = sirali.take(adet).toList();
  secilen.sort((a, b) => saatiDakikaya(a).compareTo(saatiDakikaya(b)));
  return secilen;
}

// O gün boş saat yoksa sonraki ilk uygun günü bulur (en fazla 14 gün)
Map<String, String>? sonrakiUygunGun({
  required Map<String, dynamic> calismaSaatleri,
  required int hizmetSuresi,
  required String calisanId,
  required String tarih,
  required List<Map<String, dynamic>> randevular,
}) {
  for (int i = 1; i <= 14; i++) {
    final yeniTarih = gunEkle(tarih, i);
    final saatler = saatleriListele(
      calismaSaatleri: calismaSaatleri,
      hizmetSuresi: hizmetSuresi,
      calisanId: calisanId,
      tarih: yeniTarih,
      randevular: randevular,
    );
    final bos = bosSaatler(saatler);
    if (bos.isNotEmpty) return {'date': yeniTarih, 'firstTime': bos.first};
  }
  return null;
}

// ("10:00", 45) -> "10:45"
String bitisSaati(String baslangic, int sure) => dakikayiSaate(saatiDakikaya(baslangic) + sure);
