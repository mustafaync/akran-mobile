// Giriş, kayıt ve profil ekranları

import 'package:flutter/material.dart';
import 'bilesenler.dart';
import 'renkler.dart';
import 'veri.dart';

class GirisEkrani extends StatefulWidget {
  const GirisEkrani({super.key});

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final epostaKutusu = TextEditingController();
  final sifreKutusu = TextEditingController();
  String hataMesaji = '';
  bool yukleniyor = false;

  Future<void> girisYapPressed() async {
    if (epostaKutusu.text.trim().isEmpty || sifreKutusu.text.isEmpty) {
      setState(() => hataMesaji = 'Lütfen e-posta ve şifrenizi girin.');
      return;
    }
    setState(() {
      hataMesaji = '';
      yukleniyor = true;
    });
    try {
      await girisYap(epostaKutusu.text, sifreKutusu.text);
    } catch (e) {
      setState(() {
        hataMesaji = e.toString().replaceFirst('Exception: ', '');
        yukleniyor = false;
      });
    }
  }

  void demoDoldur(String eposta) {
    setState(() {
      epostaKutusu.text = eposta;
      sifreKutusu.text = '123456';
      hataMesaji = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renk.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Image.asset('assets/logo.png', width: 96, height: 88),
                      const SizedBox(height: 8),
                      const Text('AKRAN',
                          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Renk.text, letterSpacing: 2)),
                      const SizedBox(height: 4),
                      const Text('Akıllı · Kolay · Randevu',
                          style: TextStyle(fontSize: 15, color: Renk.primary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text('Giriş Yap', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Renk.text)),
                const SizedBox(height: 16),
                AkranGirdi(etiket: 'E-posta', controller: epostaKutusu, ipucu: 'ornek@mail.com', klavye: TextInputType.emailAddress),
                AkranGirdi(etiket: 'Şifre', controller: sifreKutusu, ipucu: 'Şifreniz', gizli: true),
                if (hataMesaji != '')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(hataMesaji, style: const TextStyle(color: Renk.danger)),
                  ),
                AkranButon(baslik: 'Giriş Yap', onPressed: girisYapPressed, yukleniyor: yukleniyor),
                const SizedBox(height: 18),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const KayitEkrani())),
                    child: const Text.rich(TextSpan(
                      text: 'Hesabınız yok mu? ',
                      style: TextStyle(color: Renk.textSecondary),
                      children: [TextSpan(text: 'Kayıt olun', style: TextStyle(color: Renk.primary, fontWeight: FontWeight.w700))],
                    )),
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Renk.primaryBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Renk.primarySoft),
                  ),
                  child: Column(
                    children: [
                      const Text('Demo hesaplar (şifre: 123456)', style: TextStyle(fontSize: 13, color: Renk.textSecondary)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                              child: AkranButon(
                                  baslik: 'Müşteri', tur: 'cizgi', kucuk: true, onPressed: () => demoDoldur('musteri@akran.com'))),
                          const SizedBox(width: 10),
                          Expanded(
                              child: AkranButon(
                                  baslik: 'İşletme', tur: 'cizgi', kucuk: true, onPressed: () => demoDoldur('isletme@akran.com'))),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class KayitEkrani extends StatefulWidget {
  const KayitEkrani({super.key});

  @override
  State<KayitEkrani> createState() => _KayitEkraniState();
}

class _KayitEkraniState extends State<KayitEkrani> {
  final ad = TextEditingController();
  final eposta = TextEditingController();
  final telefon = TextEditingController();
  final sifre = TextEditingController();
  final sifreTekrar = TextEditingController();
  Map<String, String> hatalar = {};
  String hataMesaji = '';
  bool yukleniyor = false;

  Map<String, String> formuKontrolEt() {
    final h = <String, String>{};
    if (ad.text.trim().length < 3) h['ad'] = 'Ad soyad en az 3 karakter olmalı.';
    if (!eposta.text.contains('@') || !eposta.text.contains('.')) h['eposta'] = 'Geçerli bir e-posta girin.';
    if (telefon.text.replaceAll(RegExp(r'\D'), '').length < 10) h['telefon'] = 'Telefon numarası en az 10 haneli olmalı.';
    if (sifre.text.length < 6) h['sifre'] = 'Şifre en az 6 karakter olmalı.';
    if (sifre.text != sifreTekrar.text) h['sifreTekrar'] = 'Şifreler aynı değil.';
    return h;
  }

  Future<void> kayitOlPressed() async {
    final h = formuKontrolEt();
    setState(() => hatalar = h);
    if (h.isNotEmpty) return;
    setState(() {
      hataMesaji = '';
      yukleniyor = true;
    });
    try {
      await kayitOl(ad.text, eposta.text, telefon.text, sifre.text);
      if (mounted) Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      setState(() {
        hataMesaji = e.toString().replaceFirst('Exception: ', '');
        yukleniyor = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Renk.background,
      appBar: AppBar(title: const Text('Kayıt Ol')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Müşteri hesabı oluşturarak işletmelerden randevu alabilirsiniz.',
                style: TextStyle(color: Renk.textSecondary)),
            const SizedBox(height: 20),
            AkranGirdi(etiket: 'Ad Soyad', controller: ad, ipucu: 'Adınız Soyadınız', hata: hatalar['ad']),
            AkranGirdi(
                etiket: 'E-posta', controller: eposta, ipucu: 'ornek@mail.com', klavye: TextInputType.emailAddress, hata: hatalar['eposta']),
            AkranGirdi(etiket: 'Telefon', controller: telefon, ipucu: '05xx xxx xx xx', klavye: TextInputType.phone, hata: hatalar['telefon']),
            AkranGirdi(etiket: 'Şifre', controller: sifre, ipucu: 'En az 6 karakter', gizli: true, hata: hatalar['sifre']),
            AkranGirdi(etiket: 'Şifre (tekrar)', controller: sifreTekrar, ipucu: 'Şifrenizi tekrar girin', gizli: true, hata: hatalar['sifreTekrar']),
            if (hataMesaji != '')
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(hataMesaji, style: const TextStyle(color: Renk.danger)),
              ),
            AkranButon(baslik: 'Kayıt Ol', onPressed: kayitOlPressed, yukleniyor: yukleniyor),
          ],
        ),
      ),
    );
  }
}

class ProfilEkrani extends StatefulWidget {
  const ProfilEkrani({super.key});

  @override
  State<ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends State<ProfilEkrani> {
  final kullanici = oturum.value!;
  late final TextEditingController ad = TextEditingController(text: kullanici['name'] as String);
  late final TextEditingController telefon = TextEditingController(text: kullanici['phone'] as String);
  late final TextEditingController eposta = TextEditingController(text: kullanici['email'] as String);
  String isletmeAdi = '';
  bool kaydediliyor = false;

  @override
  void initState() {
    super.initState();
    isletmeYukle();
  }

  Future<void> isletmeYukle() async {
    if (kullanici['role'] == 'business') {
      final isletme = await isletmeGetir(kullanici['businessId'] as String);
      if (mounted) setState(() => isletmeAdi = isletme == null ? '' : isletme['name'] as String);
    }
  }

  Future<void> kaydet() async {
    if (ad.text.trim().length < 3) {
      mesajGoster(context, 'Eksik bilgi', 'Ad soyad en az 3 karakter olmalı.');
      return;
    }
    setState(() => kaydediliyor = true);
    await profilGuncelle(ad.text, telefon.text);
    if (!mounted) return;
    setState(() => kaydediliyor = false);
    mesajGoster(context, 'Kaydedildi', 'Profil bilgileriniz güncellendi.');
  }

  @override
  Widget build(BuildContext context) {
    final isletmeSahibi = kullanici['role'] == 'business';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Renk.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Renk.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Renk.primary,
                  child: Text((kullanici['name'] as String).substring(0, 1),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: Renk.white)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(kullanici['name'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      Text(kullanici['email'] as String, style: const TextStyle(color: Renk.textSecondary)),
                      const SizedBox(height: 4),
                      Text(isletmeSahibi ? 'İşletme sahibi · $isletmeAdi' : 'Müşteri',
                          style: const TextStyle(color: Renk.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Profil Bilgileri', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          AkranGirdi(etiket: 'Ad Soyad', controller: ad),
          AkranGirdi(etiket: 'Telefon', controller: telefon, klavye: TextInputType.phone),
          AkranGirdi(etiket: 'E-posta', controller: eposta, duzenlenebilir: false),
          AkranButon(baslik: 'Kaydet', onPressed: kaydet, yukleniyor: kaydediliyor),
          const SizedBox(height: 12),
          AkranButon(
            baslik: 'Çıkış Yap',
            tur: 'cizgi',
            onPressed: () => onayIste(context, 'Çıkış yap', 'Hesabınızdan çıkmak istiyor musunuz?', cikisYap),
          ),
          const SizedBox(height: 12),
          AkranButon(
            baslik: 'Demo verilerini sıfırla',
            tur: 'tehlike',
            onPressed: () => onayIste(
              context,
              'Demo verilerini sıfırla',
              'Tüm randevular ve değişiklikler silinip örnek veriler yeniden yüklenecek.',
              () async {
                await demoVerileriniSifirla();
                await cikisYap();
              },
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Bu sürümde veriler test amaçlı olarak telefonun hafızasında saklanmaktadır.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Renk.textMuted),
          ),
        ],
      ),
    );
  }
}
