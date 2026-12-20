// Veri katmanı: giriş/kayıt, işletmeler, hizmetler ve randevular.
// Veriler ortak Supabase veritabanındadır; web sitesi de aynı veritabanını kullanır.

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'yardimci.dart';

// Bu adres ve "publishable" anahtar herkese açık olacak şekilde tasarlanmıştır.
// Verilerin güvenliği veritabanındaki RLS kurallarıyla sağlanır. Gizli anahtar kullanılmaz.
const supabaseAdresi = 'https://ansygndkzjrvrjuxiloc.supabase.co';
const supabaseAnahtari = 'sb_publishable_oUES1vA9K5M4JUUWjkuqKA_D_m4hpx-';

final db = Supabase.instance.client;

// Giriş yapan kullanıcı. null ise giriş ekranı gösterilir.
final ValueNotifier<Map<String, dynamic>?> oturum = ValueNotifier(null);

Future<void> veritabaniniBaslat() async {
  await Supabase.initialize(url: supabaseAdresi, anonKey: supabaseAnahtari);
}

String saatMetni(dynamic saat) => (saat as String).substring(0, 5);

// ---------- Giriş / kayıt ----------

Map<String, dynamic> profilHaritasi(Map<String, dynamic> p) {
  return {
    'id': p['id'],
    'name': p['name'],
    'email': p['email'],
    'phone': p['phone'] ?? '',
    'role': p['role'],
    'businessId': p['business_id'],
    'active': p['active'],
  };
}

Future<Map<String, dynamic>?> profilYukle() async {
  final kullanici = db.auth.currentUser;
  if (kullanici == null) return null;
  final p = await db.from('profiles').select().eq('id', kullanici.id).maybeSingle();
  if (p == null) return null;
  return profilHaritasi(p);
}

Future<Map<String, dynamic>> girisYap(String eposta, String sifre) async {
  try {
    await db.auth.signInWithPassword(email: eposta.trim().toLowerCase(), password: sifre);
  } on AuthException {
    // Hangisinin yanlış olduğu söylenmez
    throw Exception('E-posta veya şifre hatalı.');
  }
  final profil = await profilYukle();
  if (profil == null) throw Exception('E-posta veya şifre hatalı.');
  if (profil['active'] == false) {
    await db.auth.signOut();
    throw Exception('Bu hesap pasif durumda. Lütfen yöneticiyle iletişime geçin.');
  }
  oturum.value = profil;
  return profil;
}

// Oturum açıldıysa true döner. E-posta doğrulaması gerekiyorsa false döner.
Future<bool> kayitOl(String ad, String eposta, String telefon, String sifre) async {
  final AuthResponse yanit;
  try {
    yanit = await db.auth.signUp(
      email: eposta.trim().toLowerCase(),
      password: sifre,
      data: {'name': ad.trim(), 'phone': telefon.trim()},
    );
  } on AuthException catch (e) {
    if (e.message.toLowerCase().contains('already')) {
      throw Exception('Bu e-posta adresiyle kayıtlı bir hesap zaten var.');
    }
    throw Exception('Kayıt yapılamadı. Lütfen bilgileri kontrol edin.');
  }
  // Bu e-posta zaten kayıtlıysa Supabase boş "identities" listesi döndürür
  final kimlikler = yanit.user?.identities;
  if (kimlikler != null && kimlikler.isEmpty) {
    throw Exception('Bu e-posta adresiyle kayıtlı bir hesap zaten var.');
  }
  if (yanit.session == null) return false;
  oturum.value = await profilYukle();
  return true;
}

// Uygulama açılınca daha önce giriş yapmış kullanıcıyı yükler
Future<void> oturumuYukle() async {
  final profil = await profilYukle();
  if (profil != null && profil['active'] != false) oturum.value = profil;
}

Future<void> cikisYap() async {
  await db.auth.signOut();
  oturum.value = null;
}

Future<void> profilGuncelle(String ad, String telefon) async {
  final aktif = oturum.value!;
  await db.from('profiles').update({'name': ad.trim(), 'phone': telefon.trim()}).eq('id', aktif['id']);
  oturum.value = {...aktif, 'name': ad.trim(), 'phone': telefon.trim()};
}

// ---------- İşletme ve hizmetler ----------

Map<String, dynamic> isletmeHaritasi(Map<String, dynamic> i, List calisanlar) {
  return {
    'id': i['id'],
    'name': i['name'],
    'category': i['category'],
    'address': i['address'],
    'phone': i['phone'],
    'description': i['description'],
    'rating': i['rating'],
    'workingHours': {'start': i['work_start'], 'end': i['work_end'], 'days': List<int>.from(i['work_days'] as List)},
    'employees': calisanlar
        .where((c) => c['business_id'] == i['id'])
        .map((c) => {'id': c['id'], 'name': c['name']})
        .toList(),
  };
}

// Müşteri ekranında yalnızca aktif işletmeler listelenir
Future<List<Map<String, dynamic>>> isletmeleriGetir() async {
  final isletmeler = await db.from('businesses').select().eq('active', true).order('id');
  final calisanlar = await db.from('employees').select().order('id');
  return isletmeler.map((i) => isletmeHaritasi(i, calisanlar)).toList();
}

Future<Map<String, dynamic>?> isletmeGetir(String id) async {
  final i = await db.from('businesses').select().eq('id', id).maybeSingle();
  if (i == null) return null;
  final calisanlar = await db.from('employees').select().eq('business_id', id);
  return isletmeHaritasi(i, calisanlar);
}

Future<List<Map<String, dynamic>>> hizmetleriGetir(String isletmeId) async {
  final liste = await db.from('services').select().eq('business_id', isletmeId).order('id');
  return liste
      .map((h) => {'id': h['id'], 'businessId': h['business_id'], 'name': h['name'], 'duration': h['duration'], 'price': h['price']})
      .toList();
}

// id varsa günceller, yoksa yeni hizmet ekler
Future<void> hizmetKaydet(Map<String, dynamic> hizmet) async {
  final satir = {
    'business_id': hizmet['businessId'],
    'name': hizmet['name'],
    'duration': hizmet['duration'],
    'price': hizmet['price'],
  };
  if (hizmet['id'] != null) {
    await db.from('services').update(satir).eq('id', hizmet['id']);
  } else {
    await db.from('services').insert(satir);
  }
}

Future<void> hizmetSil(String id) async {
  await db.from('services').delete().eq('id', id);
}

Future<void> calismaSaatleriniGuncelle(String isletmeId, Map<String, dynamic> saatler) async {
  await db
      .from('businesses')
      .update({'work_start': saatler['start'], 'work_end': saatler['end'], 'work_days': saatler['days']})
      .eq('id', isletmeId);
}

// ---------- Randevular ----------

const durumYazilari = {
  'pending': 'Onay bekliyor',
  'approved': 'Onaylandı',
  'cancelled': 'İptal edildi',
  'completed': 'Tamamlandı',
  'noshow': 'Gelmedi',
};

Map<String, dynamic> randevuHaritasi(Map<String, dynamic> r) {
  return {
    'id': r['id'],
    'businessId': r['business_id'],
    'businessName': r['business_name'] ?? '',
    'customerId': r['customer_id'] ?? '',
    'customerName': r['customer_name'] ?? '',
    'serviceId': r['service_id'] ?? '',
    'serviceName': r['service_name'] ?? '',
    'price': r['price'] ?? 0,
    'employeeId': r['employee_id'],
    'employeeName': r['employee_name'] ?? '',
    'date': r['date'],
    'startTime': saatMetni(r['start_time']),
    'endTime': saatMetni(r['end_time']),
    'status': r['status'],
  };
}

// Kullanıcının görebildiği randevular + başkalarının dolu saatleri (kişisel bilgi olmadan)
Future<List<Map<String, dynamic>>> tumRandevular() async {
  final kendi = await db.from('appointments').select();
  final liste = kendi.map(randevuHaritasi).toList();
  final idler = liste.map((r) => r['id']).toSet();
  final isletmeler = await db.from('businesses').select('id');
  for (final i in isletmeler) {
    final dolu = await db.rpc('dolu_saatler', params: {'p_business': i['id']});
    for (final r in dolu as List) {
      if (!idler.contains(r['id'])) liste.add(randevuHaritasi(r));
    }
  }
  return liste;
}

Future<List<Map<String, dynamic>>> musteriRandevulari(String musteriId) async {
  final liste = await db.from('appointments').select().eq('customer_id', musteriId);
  return liste.map(randevuHaritasi).toList();
}

Future<List<Map<String, dynamic>>> isletmeRandevulari(String isletmeId) async {
  final liste = await db.from('appointments').select().eq('business_id', isletmeId);
  return liste.map(randevuHaritasi).toList();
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

// Çakışma kontrolü veritabanında da yapılır; aynı anda iki kişi aynı saati alamaz
Future<void> randevuOlustur({
  required Map<String, dynamic> musteri,
  required Map<String, dynamic> isletme,
  required Map<String, dynamic> hizmet,
  required Map<String, dynamic> calisan,
  required String tarih,
  required String baslangic,
}) async {
  if (!isletmeAcikMi(isletme['workingHours'] as Map<String, dynamic>, tarih)) {
    throw Exception('İşletme seçilen gün kapalıdır.');
  }
  if (tarih.compareTo(bugunAnahtari()) < 0 || (tarih == bugunAnahtari() && saatiDakikaya(baslangic) <= suAnkiDakika())) {
    throw Exception('Geçmiş bir saate randevu alınamaz.');
  }
  try {
    await db.from('appointments').insert({
      'business_id': isletme['id'],
      'business_name': isletme['name'],
      'customer_id': musteri['id'],
      'customer_name': musteri['name'],
      'service_id': hizmet['id'],
      'service_name': hizmet['name'],
      'price': hizmet['price'],
      'employee_id': calisan['id'],
      'employee_name': calisan['name'],
      'date': tarih,
      'start_time': baslangic,
      'end_time': bitisSaati(baslangic, hizmet['duration'] as int),
    });
  } on PostgrestException catch (e) {
    if (e.message.contains('isletme_kapali')) throw Exception('İşletme seçilen gün kapalıdır.');
    if (e.message.contains('gecmis_tarih')) throw Exception('Geçmiş bir saate randevu alınamaz.');
    throw Exception('Bu saat az önce doldu. Lütfen başka bir saat seçin.');
  }
}

Future<void> randevuDurumuDegistir(String id, String durum) async {
  await db.from('appointments').update({'status': durum}).eq('id', id);
}
