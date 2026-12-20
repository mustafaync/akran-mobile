// İşletme sahibi ekranları: gelen randevular, günlük takvim, hizmetler, çalışma saatleri

import 'package:flutter/material.dart';
import 'bilesenler.dart';
import 'renkler.dart';
import 'veri.dart';
import 'yardimci.dart';

class GelenRandevularEkrani extends StatefulWidget {
  const GelenRandevularEkrani({super.key});

  @override
  State<GelenRandevularEkrani> createState() => _GelenRandevularEkraniState();
}

class _GelenRandevularEkraniState extends State<GelenRandevularEkrani> {
  List<Map<String, dynamic>> randevular = [];
  String filtre = 'pending';
  final filtreler = const [
    {'key': 'pending', 'label': 'Onay bekleyen'},
    {'key': 'approved', 'label': 'Onaylanan'},
    {'key': 'cancelled', 'label': 'İptal'},
    {'key': 'all', 'label': 'Tümü'},
  ];

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    final liste = randevulariSirala(await isletmeRandevulari(oturum.value!['businessId'] as String));
    if (mounted) setState(() => randevular = liste);
  }

  Future<void> onayla(Map<String, dynamic> r) async {
    await randevuDurumuDegistir(r['id'] as String, 'approved');
    await yukle();
  }

  void iptalEt(Map<String, dynamic> r) {
    onayIste(context, 'Randevuyu iptal et', '${r['customerName']} adlı müşterinin randevusu iptal edilsin mi?', () async {
      await randevuDurumuDegistir(r['id'] as String, 'cancelled');
      await yukle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bugun = bugunAnahtari();
    final yaklasan = randevular.where((r) => (r['date'] as String).compareTo(bugun) >= 0).toList();
    final gosterilen = filtre == 'all' ? yaklasan : yaklasan.where((r) => r['status'] == filtre).toList();
    final bekleyenSayisi = yaklasan.where((r) => r['status'] == 'pending').length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in filtreler)
                Secenek(
                  yazi: '${f['label']}${f['key'] == 'pending' && bekleyenSayisi > 0 ? ' ($bekleyenSayisi)' : ''}',
                  secili: filtre == f['key'],
                  onTap: () => setState(() => filtre = f['key']!),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              if (gosterilen.isEmpty) const BosDurum(ikon: Icons.inbox_outlined, baslik: 'Bu listede randevu yok'),
              for (final r in gosterilen)
                RandevuKarti(
                  randevu: r,
                  musteriyiGoster: true,
                  dugmeler: [
                    if (r['status'] == 'pending') AkranButon(baslik: 'Onayla', kucuk: true, onPressed: () => onayla(r)),
                    if (r['status'] != 'cancelled') AkranButon(baslik: 'İptal Et', tur: 'cizgi', kucuk: true, onPressed: () => iptalEt(r)),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class GunlukTakvimEkrani extends StatefulWidget {
  const GunlukTakvimEkrani({super.key});

  @override
  State<GunlukTakvimEkrani> createState() => _GunlukTakvimEkraniState();
}

class _GunlukTakvimEkraniState extends State<GunlukTakvimEkrani> {
  Map<String, dynamic>? isletme;
  List<Map<String, dynamic>> randevular = [];
  String seciliTarih = bugunAnahtari();

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    final id = oturum.value!['businessId'] as String;
    final i = await isletmeGetir(id);
    final r = randevulariSirala(await isletmeRandevulari(id));
    if (mounted) {
      setState(() {
        isletme = i;
        randevular = r;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final i = isletme;
    if (i == null) return const SizedBox();
    final saatler = i['workingHours'] as Map<String, dynamic>;
    final gunluk = randevular.where((r) => r['date'] == seciliTarih && r['status'] != 'cancelled').toList();
    final acik = isletmeAcikMi(saatler, seciliTarih);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: const BoxDecoration(color: Renk.white, border: Border(bottom: BorderSide(color: Renk.border))),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Önceki gün',
                icon: const Icon(Icons.chevron_left, color: Renk.primary),
                onPressed: () => setState(() => seciliTarih = gunEkle(seciliTarih, -1)),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(tarihUzun(seciliTarih), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Renk.text)),
                    if (seciliTarih != bugunAnahtari())
                      GestureDetector(
                        onTap: () => setState(() => seciliTarih = bugunAnahtari()),
                        child: const Text('Bugüne dön', style: TextStyle(color: Renk.primary, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Sonraki gün',
                icon: const Icon(Icons.chevron_right, color: Renk.primary),
                onPressed: () => setState(() => seciliTarih = gunEkle(seciliTarih, 1)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Renk.primaryBg, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(acik ? 'Çalışma saatleri: ${saatler['start']} - ${saatler['end']}' : 'İşletme bu gün kapalı',
                        style: const TextStyle(color: Renk.textSecondary)),
                    Text('${gunluk.length} randevu', style: const TextStyle(color: Renk.primary, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              for (final e in (i['employees'] as List)) calisanBolumu(Map<String, dynamic>.from(e as Map), gunluk),
            ],
          ),
        ),
      ],
    );
  }

  Widget calisanBolumu(Map<String, dynamic> calisan, List<Map<String, dynamic>> gunluk) {
    final liste = gunluk.where((r) => r['employeeId'] == calisan['id']).toList();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_circle_outlined, size: 20, color: Renk.primary),
              const SizedBox(width: 6),
              Text(calisan['name'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Renk.text)),
            ],
          ),
          const SizedBox(height: 8),
          if (liste.isEmpty) const Text('Randevu yok', style: TextStyle(color: Renk.textMuted)),
          for (final r in liste)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 52,
                    child: Column(
                      children: [
                        Text(r['startTime'] as String, style: const TextStyle(fontWeight: FontWeight.w700, color: Renk.text)),
                        Text(r['endTime'] as String, style: const TextStyle(fontSize: 12, color: Renk.textMuted)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: r['status'] == 'pending' ? Renk.warningSoft : Renk.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r['customerName'] as String, style: const TextStyle(fontWeight: FontWeight.w700, color: Renk.text)),
                          Text(r['serviceName'] as String, style: const TextStyle(color: Renk.textSecondary)),
                          const SizedBox(height: 6),
                          DurumRozeti(durum: r['status'] as String),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HizmetlerEkrani extends StatefulWidget {
  const HizmetlerEkrani({super.key});

  @override
  State<HizmetlerEkrani> createState() => _HizmetlerEkraniState();
}

class _HizmetlerEkraniState extends State<HizmetlerEkrani> {
  List<Map<String, dynamic>> hizmetler = [];

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    final liste = await hizmetleriGetir(oturum.value!['businessId'] as String);
    if (mounted) setState(() => hizmetler = liste);
  }

  Future<void> formAc(Map<String, dynamic>? hizmet) async {
    await Navigator.push(context, MaterialPageRoute(builder: (c) => HizmetFormuEkrani(hizmet: hizmet)));
    await yukle();
  }

  void sil(Map<String, dynamic> h) {
    onayIste(context, 'Hizmeti sil', '"${h['name']}" hizmeti silinsin mi?', () async {
      await hizmetSil(h['id'] as String);
      await yukle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (hizmetler.isEmpty) const BosDurum(ikon: Icons.content_cut, baslik: 'Henüz hizmet eklenmedi'),
              for (final h in hizmetler)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Renk.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Renk.border)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h['name'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Renk.text)),
                            Text('${h['duration']} dakika · ${h['price']} ₺', style: const TextStyle(color: Renk.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(tooltip: '${h['name']} düzenle', icon: const Icon(Icons.edit_outlined, color: Renk.primary), onPressed: () => formAc(h)),
                      IconButton(tooltip: '${h['name']} sil', icon: const Icon(Icons.delete_outline, color: Renk.danger), onPressed: () => sil(h)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(color: Renk.white, border: Border(top: BorderSide(color: Renk.border))),
          child: SizedBox(width: double.infinity, child: AkranButon(baslik: '+ Yeni Hizmet Ekle', onPressed: () => formAc(null))),
        ),
      ],
    );
  }
}

class HizmetFormuEkrani extends StatefulWidget {
  final Map<String, dynamic>? hizmet;

  const HizmetFormuEkrani({super.key, this.hizmet});

  @override
  State<HizmetFormuEkrani> createState() => _HizmetFormuEkraniState();
}

class _HizmetFormuEkraniState extends State<HizmetFormuEkrani> {
  late final TextEditingController ad = TextEditingController(text: widget.hizmet == null ? '' : widget.hizmet!['name'] as String);
  late final TextEditingController fiyat = TextEditingController(text: widget.hizmet == null ? '' : '${widget.hizmet!['price']}');
  late int sure = widget.hizmet == null ? 30 : widget.hizmet!['duration'] as int;
  Map<String, String> hatalar = {};
  final sureSecenekleri = const [15, 30, 45, 60, 90, 120];

  Future<void> kaydet() async {
    final h = <String, String>{};
    if (ad.text.trim().length < 2) h['ad'] = 'Hizmet adı en az 2 karakter olmalı.';
    final fiyatSayisi = double.tryParse(fiyat.text.replaceAll(',', '.')) ?? 0;
    if (fiyatSayisi <= 0) h['fiyat'] = 'Geçerli bir fiyat girin.';
    setState(() => hatalar = h);
    if (h.isNotEmpty) return;

    await hizmetKaydet({
      'id': widget.hizmet?['id'],
      'businessId': oturum.value!['businessId'],
      'name': ad.text.trim(),
      'duration': sure,
      'price': fiyatSayisi == fiyatSayisi.roundToDouble() ? fiyatSayisi.toInt() : fiyatSayisi,
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final duzenleme = widget.hizmet != null;
    return Scaffold(
      backgroundColor: Renk.background,
      appBar: AppBar(title: Text(duzenleme ? 'Hizmeti Düzenle' : 'Yeni Hizmet')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AkranGirdi(etiket: 'Hizmet adı', controller: ad, ipucu: 'Örn: Saç Kesimi', hata: hatalar['ad']),
            const Text('Süre', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Renk.textSecondary)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final s in sureSecenekleri) Secenek(yazi: '$s dk', secili: sure == s, onTap: () => setState(() => sure = s))],
            ),
            const SizedBox(height: 14),
            AkranGirdi(etiket: 'Fiyat (₺)', controller: fiyat, ipucu: 'Örn: 300', klavye: TextInputType.number, hata: hatalar['fiyat']),
            AkranButon(baslik: duzenleme ? 'Değişiklikleri Kaydet' : 'Hizmeti Ekle', onPressed: kaydet),
          ],
        ),
      ),
    );
  }
}

class CalismaSaatleriEkrani extends StatefulWidget {
  const CalismaSaatleriEkrani({super.key});

  @override
  State<CalismaSaatleriEkrani> createState() => _CalismaSaatleriEkraniState();
}

class _CalismaSaatleriEkraniState extends State<CalismaSaatleriEkrani> {
  String acilis = '09:00';
  String kapanis = '19:00';
  List<int> acikGunler = [];
  bool kaydediliyor = false;
  final haftaSirasi = const [1, 2, 3, 4, 5, 6, 0];

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    final i = await isletmeGetir(oturum.value!['businessId'] as String);
    if (i == null || !mounted) return;
    final saatler = i['workingHours'] as Map<String, dynamic>;
    setState(() {
      acilis = saatler['start'] as String;
      kapanis = saatler['end'] as String;
      acikGunler = (saatler['days'] as List).map((g) => g as int).toList();
    });
  }

  // Saat 30 dakika artar veya azalır
  String saatiDegistir(String saat, int yon) {
    final yeni = saatiDakikaya(saat) + yon * 30;
    if (yeni < 0 || yeni > 24 * 60 - 30) return saat;
    return dakikayiSaate(yeni);
  }

  void gunDegistir(int gun) {
    setState(() {
      if (acikGunler.contains(gun)) {
        acikGunler = acikGunler.where((g) => g != gun).toList();
      } else {
        acikGunler = [...acikGunler, gun];
      }
    });
  }

  Future<void> kaydet() async {
    if (saatiDakikaya(acilis) >= saatiDakikaya(kapanis)) {
      mesajGoster(context, 'Hatalı saat', 'Kapanış saati açılış saatinden sonra olmalıdır.');
      return;
    }
    if (acikGunler.isEmpty) {
      mesajGoster(context, 'Gün seçilmedi', 'En az bir çalışma günü seçmelisiniz.');
      return;
    }
    setState(() => kaydediliyor = true);
    await calismaSaatleriniGuncelle(oturum.value!['businessId'] as String, {'start': acilis, 'end': kapanis, 'days': acikGunler});
    if (!mounted) return;
    setState(() => kaydediliyor = false);
    mesajGoster(context, 'Kaydedildi', 'Çalışma saatleri güncellendi. Müşteriler artık yeni saatlere göre randevu alabilir.');
  }

  Widget saatSecici(String etiket, String saat, VoidCallback azalt, VoidCallback artir) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiket, style: const TextStyle(fontSize: 16, color: Renk.text)),
          Row(
            children: [
              IconButton(tooltip: '$etiket saatini azalt', icon: const Icon(Icons.remove, color: Renk.primary), onPressed: azalt),
              Text(saat, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Renk.text)),
              IconButton(tooltip: '$etiket saatini artır', icon: const Icon(Icons.add, color: Renk.primary), onPressed: artir),
            ],
          ),
        ],
      ),
    );
  }

  Widget kart(List<Widget> icerik) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Renk.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Renk.border)),
        child: Column(children: icerik),
      );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Saatler', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Renk.text)),
          const SizedBox(height: 10),
          kart([
            saatSecici('Açılış', acilis, () => setState(() => acilis = saatiDegistir(acilis, -1)), () => setState(() => acilis = saatiDegistir(acilis, 1))),
            const Divider(),
            saatSecici('Kapanış', kapanis, () => setState(() => kapanis = saatiDegistir(kapanis, -1)), () => setState(() => kapanis = saatiDegistir(kapanis, 1))),
          ]),
          const SizedBox(height: 20),
          const Text('Açık günler', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Renk.text)),
          const SizedBox(height: 10),
          kart([
            for (final gun in haftaSirasi)
              GestureDetector(
                onTap: () => gunDegistir(gun),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(gunAdi(gun), style: const TextStyle(fontSize: 16, color: Renk.text)),
                      Row(
                        children: [
                          Text(acikGunler.contains(gun) ? 'Açık' : 'Kapalı',
                              style: TextStyle(color: acikGunler.contains(gun) ? Renk.primary : Renk.textMuted, fontWeight: FontWeight.w600)),
                          const SizedBox(width: 8),
                          Icon(acikGunler.contains(gun) ? Icons.check_box : Icons.check_box_outline_blank,
                              color: acikGunler.contains(gun) ? Renk.primary : Renk.textMuted),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 20),
          AkranButon(baslik: 'Kaydet', onPressed: kaydet, yukleniyor: kaydediliyor),
        ],
      ),
    );
  }
}
