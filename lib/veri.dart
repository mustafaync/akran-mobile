// Veri katmanı: örnek veriler, telefonda saklama ve randevu/giriş işlemleri.
// Şu an sunucu olmadığı için veriler telefonun hafızasında (SharedPreferences) tutulur.

import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'yardimci.dart';

const _isletmelerKey = 'akran-businesses';
const _hizmetlerKey = 'akran-services';
const _randevularKey = 'akran-appointments';
const _kullanicilarKey = 'akran-users';
const _aktifKullaniciKey = 'akran-current-user';
const _hazirKey = 'akran-initialized';

// Giriş yapan kullanıcı. null ise giriş ekranı gösterilir.
final ValueNotifier<Map<String, dynamic>?> oturum = ValueNotifier(null);

const _haftaIci = [1, 2, 3, 4, 5, 6];

final List<Map<String, dynamic>> ornekIsletmeler = [
  {
    'id': 'b1', 'name': 'Makas Berber', 'category': 'Berber',
    'address': 'Bağdat Cad. No: 112, Kadıköy / İstanbul', 'phone': '0216 555 10 20',
    'description': 'Klasik ve modern erkek saç kesimi, sakal tıraşı ve bakım hizmetleri.',
    'rating': 4.8,
    'workingHours': {'start': '09:00', 'end': '20:00', 'days': _haftaIci},
    'employees': [
      {'id': 'e1', 'name': 'Ahmet Usta'},
      {'id': 'e2', 'name': 'Emre Kaya'},
    ],
  },
  {
    'id': 'b2', 'name': 'Saç Tasarım Kuaför', 'category': 'Kuaför',
    'address': 'Atatürk Bulvarı No: 45, Beylikdüzü / İstanbul', 'phone': '0212 555 30 40',
    'description': 'Kesim, fön, boya ve saç bakımı için uzman kadromuzla hizmetinizdeyiz.',
    'rating': 4.6,
    'workingHours': {'start': '10:00', 'end': '19:00', 'days': _haftaIci},
    'employees': [
      {'id': 'e3', 'name': 'Selin Aydın'},
      {'id': 'e4', 'name': 'Zeynep Arslan'},
    ],
  },
  {
    'id': 'b3', 'name': 'Işıltı Güzellik Salonu', 'category': 'Güzellik Salonu',
    'address': 'Cumhuriyet Mah. Gül Sok. No: 8, Esenyurt / İstanbul', 'phone': '0212 555 50 60',
    'description': 'Cilt bakımı, kaş tasarımı, manikür ve pedikür hizmetleri.',
    'rating': 4.7,
    'workingHours': {'start': '10:00', 'end': '18:00', 'days': [2, 3, 4, 5, 6]},
    'employees': [
      {'id': 'e5', 'name': 'Elif Demir'},
    ],
  },
  {
    'id': 'b4', 'name': 'Usta Berber Salonu', 'category': 'Berber',
    'address': 'İstiklal Cad. No: 210, Beyoğlu / İstanbul', 'phone': '0212 555 70 80',
    'description': 'Çocuk tıraşı, damat tıraşı ve klasik ustura tıraşı.',
    'rating': 4.5,
    'workingHours': {'start': '08:30', 'end': '19:30', 'days': _haftaIci},
    'employees': [
      {'id': 'e6', 'name': 'Hasan Yıldız'},
    ],
  },
];

final List<Map<String, dynamic>> ornekHizmetler = [
  {'id': 's1', 'businessId': 'b1', 'name': 'Saç Kesimi', 'duration': 30, 'price': 300},
  {'id': 's2', 'businessId': 'b1', 'name': 'Sakal Tıraşı', 'duration': 30, 'price': 150},
  {'id': 's3', 'businessId': 'b1', 'name': 'Saç + Sakal', 'duration': 60, 'price': 400},
  {'id': 's4', 'businessId': 'b2', 'name': 'Kadın Saç Kesimi', 'duration': 60, 'price': 600},
  {'id': 's5', 'businessId': 'b2', 'name': 'Fön', 'duration': 30, 'price': 250},
  {'id': 's6', 'businessId': 'b2', 'name': 'Saç Boyama', 'duration': 120, 'price': 1500},
  {'id': 's7', 'businessId': 'b3', 'name': 'Cilt Bakımı', 'duration': 60, 'price': 900},
  {'id': 's8', 'businessId': 'b3', 'name': 'Manikür', 'duration': 30, 'price': 350},
  {'id': 's9', 'businessId': 'b3', 'name': 'Kaş Tasarımı', 'duration': 30, 'price': 250},
  {'id': 's10', 'businessId': 'b4', 'name': 'Saç Kesimi', 'duration': 30, 'price': 250},
  {'id': 's11', 'businessId': 'b4', 'name': 'Çocuk Tıraşı', 'duration': 30, 'price': 200},
];

// Demo hesapların şifresi 123456'dır. Kaydedilmeden önce özetlenir.
final List<Map<String, dynamic>> ornekKullanicilar = [
  {'id': 'u1', 'name': 'Ali Yılmaz', 'email': 'musteri@akran.com', 'phone': '0532 111 22 33', 'password': '123456', 'role': 'customer'},
  {'id': 'u2', 'name': 'Ahmet Usta', 'email': 'isletme@akran.com', 'phone': '0216 555 10 20', 'password': '123456', 'role': 'business', 'businessId': 'b1'},
];

List<Map<String, dynamic>> ornekRandevular() {
  final bugun = bugunAnahtari();
  final yarin = gunEkle(bugun, 1);
  Map<String, dynamic> r(String id, String musteriId, String musteri, String hizmetId, String hizmet, int fiyat,
      String calisanId, String calisan, String tarih, String bas, String bit, String durum) {
    return {
      'id': id, 'businessId': 'b1', 'businessName': 'Makas Berber', 'customerId': musteriId, 'customerName': musteri,
      'serviceId': hizmetId, 'serviceName': hizmet, 'price': fiyat, 'employeeId': calisanId, 'employeeName': calisan,
      'date': tarih, 'startTime': bas, 'endTime': bit, 'status': durum,
    };
  }
  return [
    r('a1', 'u1', 'Ali Yılmaz', 's1', 'Saç Kesimi', 300, 'e1', 'Ahmet Usta', yarin, '14:00', '14:30', 'approved'),
    r('a2', 'u3', 'Mehmet Demir', 's3', 'Saç + Sakal', 400, 'e1', 'Ahmet Usta', yarin, '15:00', '16:00', 'pending'),
    r('a3', 'u4', 'Can Öztürk', 's2', 'Sakal Tıraşı', 150, 'e2', 'Emre Kaya', yarin, '11:00', '11:30', 'pending'),
    r('a4', 'u5', 'Burak Şahin', 's1', 'Saç Kesimi', 300, 'e1', 'Ahmet Usta', gunEkle(bugun, 2), '10:00', '10:30', 'approved'),
  ];
}

// ---------- Saklama ----------

Future<dynamic> veriOku(String anahtar) async {
  final prefs = await SharedPreferences.getInstance();
  final metin = prefs.getString(anahtar);
  if (metin == null) return null;
  return jsonDecode(metin);
}

Future<void> veriKaydet(String anahtar, dynamic deger) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(anahtar, jsonEncode(deger));
}

Future<List<Map<String, dynamic>>> listeOku(String anahtar) async {
  final veri = await veriOku(anahtar);
  if (veri == null) return [];
  return (veri as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
}

String yeniId(String onEk) => '${onEk}_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';

// ---------- Şifre ----------

String tuzUret() {
  final rastgele = Random.secure();
  return List.generate(16, (i) => rastgele.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

String sifreOzeti(String sifre, String tuz) => sha256.convert(utf8.encode(tuz + sifre)).toString();

Map<String, dynamic> guvenliKullanici(Map<String, dynamic> kullanici) {
  final yeni = Map<String, dynamic>.from(kullanici);
  final sifre = yeni.remove('password');
  if (sifre == null) return yeni;
  final tuz = tuzUret();
  yeni['salt'] = tuz;
  yeni['passwordHash'] = sifreOzeti(sifre as String, tuz);
  return yeni;
}

Map<String, dynamic> sifresiz(Map<String, dynamic> kullanici) {
  final yeni = Map<String, dynamic>.from(kullanici);
  yeni.remove('salt');
  yeni.remove('passwordHash');
  yeni.remove('password');
  return yeni;
}

// İlk açılışta örnek verileri yazar
Future<void> ilkAcilisHazirla() async {
  final hazir = await veriOku(_hazirKey);
  if (hazir == true) return;
  await veriKaydet(_isletmelerKey, ornekIsletmeler);
  await veriKaydet(_hizmetlerKey, ornekHizmetler);
  await veriKaydet(_randevularKey, ornekRandevular());
  await veriKaydet(_kullanicilarKey, ornekKullanicilar.map(guvenliKullanici).toList());
  await veriKaydet(_hazirKey, true);
}

Future<void> demoVerileriniSifirla() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  await ilkAcilisHazirla();
}

// ---------- Giriş / kayıt ----------

Future<Map<String, dynamic>> girisYap(String eposta, String sifre) async {
  final kullanicilar = await listeOku(_kullanicilarKey);
  final aranan = eposta.trim().toLowerCase();
  Map<String, dynamic>? bulunan;
  for (final k in kullanicilar) {
    if ((k['email'] as String).toLowerCase() == aranan) bulunan = k;
  }
  // Hangisinin yanlış olduğu söylenmez
  if (bulunan == null || sifreOzeti(sifre, bulunan['salt'] as String) != bulunan['passwordHash']) {
    throw Exception('E-posta veya şifre hatalı.');
  }
  await veriKaydet(_aktifKullaniciKey, bulunan['id']);
  final temiz = sifresiz(bulunan);
  oturum.value = temiz;
  return temiz;
}

Future<Map<String, dynamic>> kayitOl(String ad, String eposta, String telefon, String sifre) async {
  final kullanicilar = await listeOku(_kullanicilarKey);
  final kayitliMi = kullanicilar.any((k) => (k['email'] as String).toLowerCase() == eposta.trim().toLowerCase());
  if (kayitliMi) {
    throw Exception('Bu e-posta adresiyle kayıtlı bir hesap zaten var.');
  }
  final tuz = tuzUret();
  final yeni = {
    'id': yeniId('u'),
    'name': ad.trim(),
    'email': eposta.trim().toLowerCase(),
    'phone': telefon.trim(),
    'role': 'customer', // uygulamadan kayıt olan herkes müşteridir
    'salt': tuz,
    'passwordHash': sifreOzeti(sifre, tuz),
  };
  await veriKaydet(_kullanicilarKey, [...kullanicilar, yeni]);
  await veriKaydet(_aktifKullaniciKey, yeni['id']);
  final temiz = sifresiz(yeni);
  oturum.value = temiz;
  return temiz;
}

// Uygulama açılınca daha önce giriş yapmış kullanıcıyı yükler
Future<void> oturumuYukle() async {
  final id = await veriOku(_aktifKullaniciKey);
  if (id == null) return;
  final kullanicilar = await listeOku(_kullanicilarKey);
  for (final k in kullanicilar) {
    if (k['id'] == id) oturum.value = sifresiz(k);
  }
}

Future<void> cikisYap() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_aktifKullaniciKey);
  oturum.value = null;
}

Future<void> profilGuncelle(String ad, String telefon) async {
  final aktif = oturum.value!;
  final kullanicilar = await listeOku(_kullanicilarKey);
  for (final k in kullanicilar) {
    if (k['id'] == aktif['id']) {
      k['name'] = ad.trim();
      k['phone'] = telefon.trim();
    }
  }
  await veriKaydet(_kullanicilarKey, kullanicilar);
  oturum.value = {...aktif, 'name': ad.trim(), 'phone': telefon.trim()};
}

// ---------- İşletme ve hizmetler ----------

Future<List<Map<String, dynamic>>> isletmeleriGetir() => listeOku(_isletmelerKey);

Future<Map<String, dynamic>?> isletmeGetir(String id) async {
  final liste = await isletmeleriGetir();
  for (final i in liste) {
    if (i['id'] == id) return i;
  }
  return null;
}

Future<List<Map<String, dynamic>>> hizmetleriGetir(String isletmeId) async {
  final liste = await listeOku(_hizmetlerKey);
  return liste.where((h) => h['businessId'] == isletmeId).toList();
}

// id varsa günceller, yoksa yeni hizmet ekler
Future<void> hizmetKaydet(Map<String, dynamic> hizmet) async {
  final liste = await listeOku(_hizmetlerKey);
  if (hizmet['id'] != null) {
    for (int i = 0; i < liste.length; i++) {
      if (liste[i]['id'] == hizmet['id']) liste[i] = {...liste[i], ...hizmet};
    }
  } else {
    liste.add({...hizmet, 'id': yeniId('s')});
  }
  await veriKaydet(_hizmetlerKey, liste);
}

Future<void> hizmetSil(String id) async {
  final liste = await listeOku(_hizmetlerKey);
  await veriKaydet(_hizmetlerKey, liste.where((h) => h['id'] != id).toList());
}

Future<void> calismaSaatleriniGuncelle(String isletmeId, Map<String, dynamic> saatler) async {
  final liste = await isletmeleriGetir();
  for (final i in liste) {
    if (i['id'] == isletmeId) i['workingHours'] = saatler;
  }
  await veriKaydet(_isletmelerKey, liste);
}

// ---------- Randevular ----------

const durumYazilari = {
  'pending': 'Onay bekliyor',
  'approved': 'Onaylandı',
  'cancelled': 'İptal edildi',
};

Future<List<Map<String, dynamic>>> tumRandevular() => listeOku(_randevularKey);

Future<List<Map<String, dynamic>>> musteriRandevulari(String musteriId) async {
  final liste = await tumRandevular();
  return liste.where((r) => r['customerId'] == musteriId).toList();
}

Future<List<Map<String, dynamic>>> isletmeRandevulari(String isletmeId) async {
  final liste = await tumRandevular();
  return liste.where((r) => r['businessId'] == isletmeId).toList();
}

// Randevuları tarih ve saate göre sıralar
List<Map<String, dynamic>> randevulariSirala(List<Map<String, dynamic>> liste) {
  final yeni = [...liste];
  yeni.sort((a, b) {
    if (a['date'] != b['date']) return (a['date'] as String).compareTo(b['date'] as String);
    return saatiDakikaya(a['startTime'] as String).compareTo(saatiDakikaya(b['startTime'] as String));
  });
  return yeni;
}

// Kaydetmeden hemen önce kurallar tekrar kontrol edilir
Future<void> randevuOlustur({
  required Map<String, dynamic> musteri,
  required Map<String, dynamic> isletme,
  required Map<String, dynamic> hizmet,
  required Map<String, dynamic> calisan,
  required String tarih,
  required String baslangic,
}) async {
  final randevular = await tumRandevular();
  final yeni = <String, dynamic>{
    'id': yeniId('a'),
    'businessId': isletme['id'],
    'businessName': isletme['name'],
    'customerId': musteri['id'],
    'customerName': musteri['name'],
    'serviceId': hizmet['id'],
    'serviceName': hizmet['name'],
    'price': hizmet['price'],
    'employeeId': calisan['id'],
    'employeeName': calisan['name'],
    'date': tarih,
    'startTime': baslangic,
    'endTime': bitisSaati(baslangic, hizmet['duration'] as int),
    'status': 'pending',
  };

  if (!isletmeAcikMi(isletme['workingHours'] as Map<String, dynamic>, tarih)) {
    throw Exception('İşletme seçilen gün kapalıdır.');
  }
  if (tarih.compareTo(bugunAnahtari()) < 0 || (tarih == bugunAnahtari() && saatiDakikaya(baslangic) <= suAnkiDakika())) {
    throw Exception('Geçmiş bir saate randevu alınamaz.');
  }
  if (carpismaVarMi(yeni, randevular)) {
    throw Exception('Bu saat az önce doldu. Lütfen başka bir saat seçin.');
  }
  await veriKaydet(_randevularKey, [...randevular, yeni]);
}

Future<void> randevuDurumuDegistir(String id, String durum) async {
  final liste = await tumRandevular();
  for (final r in liste) {
    if (r['id'] == id) r['status'] = durum;
  }
  await veriKaydet(_randevularKey, liste);
}
