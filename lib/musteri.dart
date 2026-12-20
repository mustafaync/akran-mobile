// Müşteri ekranları: işletme listesi, işletme detayı, randevu alma, randevularım

import 'package:flutter/material.dart';
import 'bilesenler.dart';
import 'renkler.dart';
import 'veri.dart';
import 'yardimci.dart';

// Alt menüde hangi sekmenin açık olduğu (randevu alınca "Randevularım"a geçmek için)
final ValueNotifier<int> musteriSekmesi = ValueNotifier(0);

class IsletmelerEkrani extends StatefulWidget {
  const IsletmelerEkrani({super.key});

  @override
  State<IsletmelerEkrani> createState() => _IsletmelerEkraniState();
}

class _IsletmelerEkraniState extends State<IsletmelerEkrani> {
  List<Map<String, dynamic>> isletmeler = [];
  String aramaMetni = '';
  String seciliKategori = 'Tümü';
  final kategoriler = ['Tümü', 'Berber', 'Kuaför', 'Güzellik Salonu'];

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    final liste = await isletmeleriGetir();
    if (mounted) setState(() => isletmeler = liste);
  }

  @override
  Widget build(BuildContext context) {
    final ilkAd = (oturum.value!['name'] as String).split(' ')[0];
    final arama = aramaMetni.trim().toLowerCase();
    final filtreli = isletmeler.where((i) {
      final kategoriUyar = seciliKategori == 'Tümü' || i['category'] == seciliKategori;
      final aramaUyar = arama == '' ||
          (i['name'] as String).toLowerCase().contains(arama) ||
          (i['address'] as String).toLowerCase().contains(arama);
      return kategoriUyar && aramaUyar;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Merhaba, $ilkAd 👋', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Renk.text)),
        const SizedBox(height: 4),
        const Text('Bugün hangi hizmet için randevu almak istersiniz?', style: TextStyle(color: Renk.textSecondary)),
        const SizedBox(height: 16),
        TextField(
          onChanged: (t) => setState(() => aramaMetni = t),
          decoration: InputDecoration(
            hintText: 'İşletme veya semt ara',
            prefixIcon: const Icon(Icons.search, size: 20, color: Renk.textMuted),
            filled: true,
            fillColor: Renk.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Renk.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Renk.border)),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in kategoriler) Secenek(yazi: k, secili: k == seciliKategori, onTap: () => setState(() => seciliKategori = k)),
          ],
        ),
        const SizedBox(height: 16),
        if (filtreli.isEmpty) const BosDurum(ikon: Icons.search, baslik: 'İşletme bulunamadı', mesaj: 'Farklı bir arama deneyin.'),
        for (final i in filtreli) isletmeKarti(i),
      ],
    );
  }

  Widget isletmeKarti(Map<String, dynamic> i) {
    final saatler = i['workingHours'] as Map<String, dynamic>;
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (c) => IsletmeDetayEkrani(isletmeId: i['id'] as String))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Renk.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Renk.border)),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: Renk.primarySoft, borderRadius: BorderRadius.circular(12)),
              child: Icon(i['category'] == 'Berber' ? Icons.content_cut : Icons.auto_awesome, color: Renk.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(i['name'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Renk.text)),
                  Text(i['category'] as String, style: const TextStyle(fontSize: 13, color: Renk.primary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(i['address'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: Renk.textSecondary)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Renk.warning),
                      const SizedBox(width: 4),
                      Text('${i['rating']}', style: const TextStyle(fontSize: 13, color: Renk.textSecondary)),
                      const SizedBox(width: 10),
                      const Icon(Icons.access_time, size: 14, color: Renk.textSecondary),
                      const SizedBox(width: 4),
                      Text('${saatler['start']} - ${saatler['end']}', style: const TextStyle(fontSize: 13, color: Renk.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Renk.textMuted),
          ],
        ),
      ),
    );
  }
}

class IsletmeDetayEkrani extends StatefulWidget {
  final String isletmeId;

  const IsletmeDetayEkrani({super.key, required this.isletmeId});

  @override
  State<IsletmeDetayEkrani> createState() => _IsletmeDetayEkraniState();
}

class _IsletmeDetayEkraniState extends State<IsletmeDetayEkrani> {
  Map<String, dynamic>? isletme;
  List<Map<String, dynamic>> hizmetler = [];

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    final i = await isletmeGetir(widget.isletmeId);
    final h = await hizmetleriGetir(widget.isletmeId);
    if (mounted) {
      setState(() {
        isletme = i;
        hizmetler = h;
      });
    }
  }

  Widget bilgiSatiri(IconData ikon, String yazi) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, size: 18, color: Renk.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(yazi, style: const TextStyle(color: Renk.text))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i = isletme;
    if (i == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('İşletme Detayı')),
        body: const Center(child: CircularProgressIndicator(color: Renk.primary)),
      );
    }
    final saatler = i['workingHours'] as Map<String, dynamic>;
    final gunler = (saatler['days'] as List).map((g) => g as int).toList();
    final siraliGunler = [1, 2, 3, 4, 5, 6, 0].where((g) => gunler.contains(g)).map(gunAdi).join(', ');
    final calisanlar = (i['employees'] as List).map((e) => (e as Map)['name']).join(', ');

    return Scaffold(
      backgroundColor: Renk.background,
      appBar: AppBar(title: const Text('İşletme Detayı')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Renk.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Renk.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(i['name'] as String, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Renk.text)),
                Text(i['category'] as String, style: const TextStyle(color: Renk.primary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Text(i['description'] as String, style: const TextStyle(color: Renk.textSecondary, height: 1.4)),
                bilgiSatiri(Icons.location_on_outlined, i['address'] as String),
                bilgiSatiri(Icons.call_outlined, i['phone'] as String),
                bilgiSatiri(Icons.access_time, '${saatler['start']} - ${saatler['end']}'),
                bilgiSatiri(Icons.calendar_today_outlined, siraliGunler),
                bilgiSatiri(Icons.people_outline, calisanlar),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Hizmetler', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Renk.text)),
          const SizedBox(height: 12),
          if (hizmetler.isEmpty) const Text('Bu işletme henüz hizmet eklememiş.', style: TextStyle(color: Renk.textSecondary)),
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
                        const SizedBox(height: 2),
                        Text('${h['duration']} dk · ${h['price']} ₺', style: const TextStyle(color: Renk.textSecondary)),
                      ],
                    ),
                  ),
                  AkranButon(
                    baslik: 'Randevu Al',
                    kucuk: true,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (c) => RandevuAlEkrani(isletmeId: i['id'] as String, hizmetId: h['id'] as String)),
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

class RandevuAlEkrani extends StatefulWidget {
  final String isletmeId;
  final String hizmetId;

  const RandevuAlEkrani({super.key, required this.isletmeId, required this.hizmetId});

  @override
  State<RandevuAlEkrani> createState() => _RandevuAlEkraniState();
}

class _RandevuAlEkraniState extends State<RandevuAlEkrani> {
  Map<String, dynamic>? isletme;
  Map<String, dynamic>? hizmet;
  List<Map<String, dynamic>> randevular = [];
  Map<String, dynamic>? seciliCalisan;
  String seciliTarih = bugunAnahtari();
  String? seciliSaat;
  List<String> oneriler = [];
  bool kaydediliyor = false;

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    final i = await isletmeGetir(widget.isletmeId);
    final hizmetler = await hizmetleriGetir(widget.isletmeId);
    final r = await tumRandevular();
    if (!mounted || i == null) return;
    setState(() {
      isletme = i;
      hizmet = hizmetler.firstWhere((h) => h['id'] == widget.hizmetId);
      seciliCalisan = Map<String, dynamic>.from((i['employees'] as List).first as Map);
      randevular = r;
    });
  }

  void calisanSec(Map<String, dynamic> c) {
    setState(() {
      seciliCalisan = c;
      seciliSaat = null;
      oneriler = [];
    });
  }

  void tarihSec(String tarih) {
    setState(() {
      seciliTarih = tarih;
      seciliSaat = null;
      oneriler = [];
    });
  }

  Future<void> onayla() async {
    setState(() => kaydediliyor = true);
    try {
      await randevuOlustur(
        musteri: oturum.value!,
        isletme: isletme!,
        hizmet: hizmet!,
        calisan: seciliCalisan!,
        tarih: seciliTarih,
        baslangic: seciliSaat!,
      );
      if (!mounted) return;
      await mesajGoster(context, 'Randevu talebiniz alındı',
          'İşletme onayladığında randevunuzun durumu "Onaylandı" olarak görünecek.');
      if (!mounted) return;
      musteriSekmesi.value = 1; // Randevularım
      Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      if (!mounted) return;
      await mesajGoster(context, 'Randevu oluşturulamadı', e.toString().replaceFirst('Exception: ', ''));
      final r = await tumRandevular();
      if (mounted) {
        setState(() {
          randevular = r;
          seciliSaat = null;
        });
      }
    }
    if (mounted) setState(() => kaydediliyor = false);
  }

  void saatDokunuldu(Map<String, dynamic> saat, List<String> bos) {
    if (saat['available'] == true) {
      setState(() {
        seciliSaat = saat['time'] as String;
        oneriler = [];
      });
    } else if (saat['reason'] == 'full') {
      setState(() {
        seciliSaat = null;
        oneriler = alternatifSaatler(bos, saat['time'] as String, 3);
      });
    }
  }

  Widget adim(String baslik) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(baslik, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Renk.text)),
      );

  Widget oneriKutusu(List<Widget> icerik) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Renk.warningSoft, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: icerik),
      );

  @override
  Widget build(BuildContext context) {
    final i = isletme;
    final h = hizmet;
    final c = seciliCalisan;
    if (i == null || h == null || c == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Randevu Al')),
        body: const Center(child: CircularProgressIndicator(color: Renk.primary)),
      );
    }
    final saatBilgisi = i['workingHours'] as Map<String, dynamic>;
    final saatler = saatleriListele(
      calismaSaatleri: saatBilgisi,
      hizmetSuresi: h['duration'] as int,
      calisanId: c['id'] as String,
      tarih: seciliTarih,
      randevular: randevular,
    );
    final bos = bosSaatler(saatler);
    final kapali = !isletmeAcikMi(saatBilgisi, seciliTarih);
    final sonraki = bos.isEmpty
        ? sonrakiUygunGun(
            calismaSaatleri: saatBilgisi,
            hizmetSuresi: h['duration'] as int,
            calisanId: c['id'] as String,
            tarih: seciliTarih,
            randevular: randevular,
          )
        : null;

    return Scaffold(
      backgroundColor: Renk.background,
      appBar: AppBar(title: const Text('Randevu Al')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Renk.primarySoft, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(i['name'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Renk.text)),
                      Text('${h['name']} · ${h['duration']} dk · ${h['price']} ₺', style: const TextStyle(color: Renk.primary, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                adim('1. Çalışan seçin'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final e in (i['employees'] as List))
                      Secenek(
                        yazi: (e as Map)['name'] as String,
                        secili: e['id'] == c['id'],
                        onTap: () => calisanSec(Map<String, dynamic>.from(e)),
                      ),
                  ],
                ),
                adim('2. Tarih seçin'),
                SizedBox(
                  height: 78,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final tarih in sonrakiGunler(14)) tarihKutusu(tarih, saatBilgisi),
                    ],
                  ),
                ),
                adim('3. Saat seçin'),
                if (oneriler.isNotEmpty)
                  oneriKutusu([
                    const Text('Bu saat dolu. Size en yakın boş saatler:', style: TextStyle(color: Renk.text)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in oneriler) Secenek(yazi: s, onTap: () => setState(() {
                              seciliSaat = s;
                              oneriler = [];
                            })),
                      ],
                    ),
                  ]),
                if (bos.isEmpty && sonraki != null)
                  oneriKutusu([
                    Text('Bu gün için boş saat yok. İlk uygun zaman: ${tarihUzun(sonraki['date']!)} ${sonraki['firstTime']}',
                        style: const TextStyle(color: Renk.text)),
                    const SizedBox(height: 8),
                    AkranButon(
                      baslik: 'Bu tarihe git',
                      tur: 'cizgi',
                      kucuk: true,
                      onPressed: () {
                        tarihSec(sonraki['date']!);
                        setState(() => seciliSaat = sonraki['firstTime']);
                      },
                    ),
                  ]),
                if (kapali)
                  const Text('İşletme bu gün kapalıdır.', style: TextStyle(color: Renk.textSecondary))
                else ...[
                  Row(
                    children: const [
                      Icon(Icons.circle_outlined, size: 14, color: Renk.border),
                      SizedBox(width: 4),
                      Text('Boş  ', style: TextStyle(fontSize: 12, color: Renk.textSecondary)),
                      Icon(Icons.circle, size: 14, color: Renk.primary),
                      SizedBox(width: 4),
                      Text('Seçili  ', style: TextStyle(fontSize: 12, color: Renk.textSecondary)),
                      Icon(Icons.circle, size: 14, color: Renk.border),
                      SizedBox(width: 4),
                      Text('Dolu / Geçmiş', style: TextStyle(fontSize: 12, color: Renk.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final s in saatler) saatKutusu(s, bos)],
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Renk.white, border: Border(top: BorderSide(color: Renk.border))),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (seciliSaat != null)
                    Text(
                      '${tarihUzun(seciliTarih)}, $seciliSaat - ${bitisSaati(seciliSaat!, h['duration'] as int)} · ${c['name']}',
                      style: const TextStyle(color: Renk.text, fontWeight: FontWeight.w600),
                    )
                  else
                    const Text('Lütfen boş bir saat seçin.', style: TextStyle(color: Renk.textMuted)),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: AkranButon(
                      baslik: 'Randevuyu Onayla',
                      onPressed: seciliSaat == null ? null : onayla,
                      yukleniyor: kaydediliyor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget tarihKutusu(String tarih, Map<String, dynamic> saatBilgisi) {
    final acik = isletmeAcikMi(saatBilgisi, tarih);
    final secili = tarih == seciliTarih;
    final yaziRengi = secili ? Renk.white : Renk.text;
    return GestureDetector(
      key: ValueKey('tarih-$tarih'),
      onTap: () => tarihSec(tarih),
      child: Container(
        width: 72,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: secili ? Renk.primary : (acik ? Renk.white : Renk.background),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: secili ? Renk.primary : Renk.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(kisaGunAdi(tarih), style: TextStyle(fontSize: 12, color: yaziRengi)),
            Text(tarihKisa(tarih), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: yaziRengi)),
            if (!acik) Text('Kapalı', style: TextStyle(fontSize: 11, color: secili ? Renk.white : Renk.danger)),
          ],
        ),
      ),
    );
  }

  Widget saatKutusu(Map<String, dynamic> saat, List<String> bos) {
    final uygun = saat['available'] == true;
    final secili = saat['time'] == seciliSaat;
    return GestureDetector(
      key: ValueKey('saat-${saat['time']}'),
      onTap: saat['reason'] == 'past' ? null : () => saatDokunuldu(saat, bos),
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: secili ? Renk.primary : (uygun ? Renk.white : Renk.border),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: secili ? Renk.primary : Renk.border),
        ),
        child: Text(
          saat['time'] as String,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: secili ? Renk.white : (uygun ? Renk.text : Renk.textMuted),
            decoration: uygun ? TextDecoration.none : TextDecoration.lineThrough,
          ),
        ),
      ),
    );
  }
}

class RandevularimEkrani extends StatefulWidget {
  const RandevularimEkrani({super.key});

  @override
  State<RandevularimEkrani> createState() => _RandevularimEkraniState();
}

class _RandevularimEkraniState extends State<RandevularimEkrani> {
  List<Map<String, dynamic>> randevular = [];
  bool yaklasanSekmesi = true;

  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    final liste = randevulariSirala(await musteriRandevulari(oturum.value!['id'] as String));
    if (mounted) setState(() => randevular = liste);
  }

  void iptalEt(Map<String, dynamic> r) {
    onayIste(context, 'Randevuyu iptal et', '${r['businessName']} - ${r['startTime']} randevusunu iptal etmek istiyor musunuz?', () async {
      await randevuDurumuDegistir(r['id'] as String, 'cancelled');
      await yukle();
    });
  }

  Widget sekme(String yazi, bool aktif, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: aktif ? Renk.white : Colors.transparent, borderRadius: BorderRadius.circular(8)),
          child: Text(yazi, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: aktif ? Renk.primary : Renk.textSecondary)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bugun = bugunAnahtari();
    final yaklasan = randevular.where((r) => (r['date'] as String).compareTo(bugun) >= 0 && r['status'] != 'cancelled').toList();
    final gecmis = randevular.where((r) => (r['date'] as String).compareTo(bugun) < 0 || r['status'] == 'cancelled').toList().reversed.toList();
    final gosterilen = yaklasanSekmesi ? yaklasan : gecmis;

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: Renk.border, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              sekme('Yaklaşan (${yaklasan.length})', yaklasanSekmesi, () => setState(() => yaklasanSekmesi = true)),
              sekme('Geçmiş / İptal (${gecmis.length})', !yaklasanSekmesi, () => setState(() => yaklasanSekmesi = false)),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (gosterilen.isEmpty && yaklasanSekmesi) ...[
                const BosDurum(baslik: 'Yaklaşan randevunuz yok', mesaj: 'İşletmeler sekmesinden kolayca randevu alabilirsiniz.'),
                AkranButon(baslik: 'Randevu Al', onPressed: () => musteriSekmesi.value = 0),
              ],
              if (gosterilen.isEmpty && !yaklasanSekmesi) const BosDurum(ikon: Icons.access_time, baslik: 'Geçmiş randevu bulunmuyor'),
              for (final r in gosterilen)
                RandevuKarti(
                  randevu: r,
                  dugmeler: yaklasanSekmesi ? [AkranButon(baslik: 'İptal Et', tur: 'tehlike', kucuk: true, onPressed: () => iptalEt(r))] : [],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
