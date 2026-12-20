import 'package:flutter/material.dart';
import 'giris.dart';
import 'isletme.dart';
import 'musteri.dart';
import 'renkler.dart';
import 'veri.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await veritabaniniBaslat();
  await oturumuYukle();
  runApp(const AkranUygulamasi());
}

class AkranUygulamasi extends StatelessWidget {
  const AkranUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AKRAN',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        scaffoldBackgroundColor: Renk.background,
        colorScheme: ColorScheme.fromSeed(seedColor: Renk.primary, primary: Renk.primary),
        appBarTheme: const AppBarTheme(
          backgroundColor: Renk.white,
          foregroundColor: Renk.text,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(color: Renk.text, fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ),
      // Giriş yapılmamışsa giriş ekranı, yapılmışsa role göre alt menülü ekran
      home: ValueListenableBuilder<Map<String, dynamic>?>(
        valueListenable: oturum,
        builder: (context, kullanici, child) {
          if (kullanici == null) return const GirisEkrani();
          if (kullanici['role'] == 'business') return const IsletmeAnaEkrani();
          return const MusteriAnaEkrani();
        },
      ),
    );
  }
}

// Alt menü için sekme bilgisi
class Sekme {
  final String baslik;
  final IconData ikon;
  final Widget sayfa;

  const Sekme(this.baslik, this.ikon, this.sayfa);
}

Widget sekmeliEkran(List<Sekme> sekmeler, int secili, ValueChanged<int> degistir, {String? baslik}) {
  return Scaffold(
    appBar: AppBar(title: Text(baslik ?? sekmeler[secili].baslik)),
    body: sekmeler[secili].sayfa,
    bottomNavigationBar: BottomNavigationBar(
      currentIndex: secili,
      onTap: degistir,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Renk.white,
      selectedItemColor: Renk.primary,
      unselectedItemColor: Renk.textMuted,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      items: [for (final s in sekmeler) BottomNavigationBarItem(icon: Icon(s.ikon), label: s.baslik)],
    ),
  );
}

class MusteriAnaEkrani extends StatefulWidget {
  const MusteriAnaEkrani({super.key});

  @override
  State<MusteriAnaEkrani> createState() => _MusteriAnaEkraniState();
}

class _MusteriAnaEkraniState extends State<MusteriAnaEkrani> {
  @override
  void initState() {
    super.initState();
    musteriSekmesi.value = 0;
    musteriSekmesi.addListener(yenile);
  }

  @override
  void dispose() {
    musteriSekmesi.removeListener(yenile);
    super.dispose();
  }

  void yenile() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final sekmeler = [
      const Sekme('İşletmeler', Icons.storefront_outlined, IsletmelerEkrani()),
      const Sekme('Randevularım', Icons.calendar_today_outlined, RandevularimEkrani()),
      const Sekme('Profil', Icons.person_outline, ProfilEkrani()),
    ];
    return sekmeliEkran(sekmeler, musteriSekmesi.value, (i) => musteriSekmesi.value = i);
  }
}

class IsletmeAnaEkrani extends StatefulWidget {
  const IsletmeAnaEkrani({super.key});

  @override
  State<IsletmeAnaEkrani> createState() => _IsletmeAnaEkraniState();
}

class _IsletmeAnaEkraniState extends State<IsletmeAnaEkrani> {
  int secili = 0;

  @override
  Widget build(BuildContext context) {
    final sekmeler = [
      const Sekme('Randevular', Icons.list_alt, GelenRandevularEkrani()),
      const Sekme('Takvim', Icons.today_outlined, GunlukTakvimEkrani()),
      const Sekme('Hizmetler', Icons.content_cut, HizmetlerEkrani()),
      const Sekme('Saatler', Icons.access_time, CalismaSaatleriEkrani()),
      const Sekme('Profil', Icons.person_outline, ProfilEkrani()),
    ];
    return sekmeliEkran(
      sekmeler,
      secili,
      (i) => setState(() => secili = i),
      baslik: secili == 3 ? 'Çalışma Saatleri' : null,
    );
  }
}
