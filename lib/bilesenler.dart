// Ekranlarda ortak kullanılan küçük parçalar

import 'package:flutter/material.dart';
import 'renkler.dart';
import 'veri.dart';
import 'yardimci.dart';

// Bilgi kutusu
Future<void> mesajGoster(BuildContext context, String baslik, String mesaj) {
  return showDialog(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(baslik),
      content: Text(mesaj),
      actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tamam'))],
    ),
  );
}

// Evet / Vazgeç onay kutusu
Future<void> onayIste(BuildContext context, String baslik, String mesaj, Future<void> Function() evetOlursa) async {
  final sonuc = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(baslik),
      content: Text(mesaj),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Vazgeç')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Evet')),
      ],
    ),
  );
  if (sonuc == true) await evetOlursa();
}

// tur: 'dolu', 'cizgi' veya 'tehlike'
class AkranButon extends StatelessWidget {
  final String baslik;
  final VoidCallback? onPressed;
  final String tur;
  final bool kucuk;
  final bool yukleniyor;

  const AkranButon({
    super.key,
    required this.baslik,
    required this.onPressed,
    this.tur = 'dolu',
    this.kucuk = false,
    this.yukleniyor = false,
  });

  @override
  Widget build(BuildContext context) {
    final pasif = onPressed == null || yukleniyor;
    Color zemin = Renk.primary;
    Color yazi = Renk.white;
    Color cerceve = Renk.primary;
    if (tur == 'cizgi') {
      zemin = Renk.white;
      yazi = Renk.primary;
    } else if (tur == 'tehlike') {
      zemin = Renk.dangerSoft;
      yazi = Renk.danger;
      cerceve = Renk.dangerSoft;
    }
    if (pasif && !yukleniyor) {
      zemin = Renk.border;
      yazi = Renk.textMuted;
      cerceve = Renk.border;
    }
    return GestureDetector(
      onTap: pasif ? null : onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: kucuk ? 8 : 14, horizontal: kucuk ? 14 : 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: zemin,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cerceve),
        ),
        child: yukleniyor
            ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: yazi))
            : Text(baslik, style: TextStyle(color: yazi, fontWeight: FontWeight.w700, fontSize: kucuk ? 13 : 16)),
      ),
    );
  }
}

class AkranGirdi extends StatelessWidget {
  final String etiket;
  final TextEditingController controller;
  final String ipucu;
  final TextInputType klavye;
  final bool gizli;
  final bool duzenlenebilir;
  final String? hata;

  const AkranGirdi({
    super.key,
    required this.etiket,
    required this.controller,
    this.ipucu = '',
    this.klavye = TextInputType.text,
    this.gizli = false,
    this.duzenlenebilir = true,
    this.hata,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(etiket, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Renk.textSecondary)),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: klavye,
            obscureText: gizli,
            enabled: duzenlenebilir,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: ipucu,
              hintStyle: const TextStyle(color: Renk.textMuted),
              filled: true,
              fillColor: duzenlenebilir ? Renk.white : Renk.border,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: hata != null ? Renk.danger : Renk.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: hata != null ? Renk.danger : Renk.border),
              ),
            ),
          ),
          if (hata != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(hata!, style: const TextStyle(color: Renk.danger, fontSize: 13)),
            ),
        ],
      ),
    );
  }
}

class BosDurum extends StatelessWidget {
  final IconData ikon;
  final String baslik;
  final String mesaj;

  const BosDurum({super.key, this.ikon = Icons.event_busy_outlined, required this.baslik, this.mesaj = ''});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(ikon, size: 48, color: Renk.textMuted),
          const SizedBox(height: 12),
          Text(baslik, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Renk.text)),
          if (mesaj != '')
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(mesaj, textAlign: TextAlign.center, style: const TextStyle(color: Renk.textSecondary)),
            ),
        ],
      ),
    );
  }
}

class DurumRozeti extends StatelessWidget {
  final String durum;

  const DurumRozeti({super.key, required this.durum});

  @override
  Widget build(BuildContext context) {
    Color zemin = Renk.warningSoft;
    Color yazi = Renk.warning;
    if (durum == 'approved') {
      zemin = Renk.primarySoft;
      yazi = Renk.primary;
    } else if (durum == 'cancelled') {
      zemin = Renk.dangerSoft;
      yazi = Renk.danger;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: zemin, borderRadius: BorderRadius.circular(999)),
      child: Text(durumYazilari[durum] ?? durum, style: TextStyle(color: yazi, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class RandevuKarti extends StatelessWidget {
  final Map<String, dynamic> randevu;
  final bool musteriyiGoster;
  final List<Widget> dugmeler;

  const RandevuKarti({super.key, required this.randevu, this.musteriyiGoster = false, this.dugmeler = const []});

  Widget _satir(IconData ikon, String yazi) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(ikon, size: 16, color: Renk.textSecondary),
          const SizedBox(width: 6),
          Text(yazi, style: const TextStyle(color: Renk.textSecondary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Renk.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Renk.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  (musteriyiGoster ? randevu['customerName'] : randevu['businessName']) as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Renk.text),
                ),
              ),
              DurumRozeti(durum: randevu['status'] as String),
            ],
          ),
          const SizedBox(height: 6),
          Text('${randevu['serviceName']} · ${randevu['price']} ₺',
              style: const TextStyle(color: Renk.primary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          _satir(Icons.calendar_today_outlined, tarihUzun(randevu['date'] as String)),
          _satir(Icons.access_time, '${randevu['startTime']} - ${randevu['endTime']}'),
          _satir(Icons.person_outline, randevu['employeeName'] as String),
          if (dugmeler.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Row(
                children: [
                  for (final d in dugmeler) Expanded(child: Padding(padding: const EdgeInsets.only(right: 8), child: d)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// Seçilebilir küçük etiket
class Secenek extends StatelessWidget {
  final String yazi;
  final bool secili;
  final VoidCallback onTap;

  const Secenek({super.key, required this.yazi, this.secili = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: secili ? Renk.primary : Renk.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: secili ? Renk.primary : Renk.border),
        ),
        child: Text(yazi,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: secili ? Renk.white : Renk.textSecondary)),
      ),
    );
  }
}
