// Emülatörde gerçek uygulamayı sürer: kayıt, giriş, randevu alma ve iptal.
import 'package:akran/bilesenler.dart';
import 'package:akran/main.dart';
import 'package:akran/veri.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const tarih = String.fromEnvironment('TARIH');
const webSaat = String.fromEnvironment('WEB_SAAT');
const mobilSaat = String.fromEnvironment('MOBIL_SAAT');
const kayitEposta = String.fromEnvironment('KAYIT_EPOSTA');

Future<void> bekle(WidgetTester t, Finder f, {int saniye = 40}) async {
  for (var i = 0; i < saniye * 4; i++) {
    await t.pump(const Duration(milliseconds: 250));
    if (f.evaluate().isNotEmpty) return;
  }
  final metinler = find.byType(Text).evaluate().map((e) => (e.widget as Text).data).whereType<String>().join(' | ');
  throw TestFailure('Ekranda bulunamadı: $f. Ekrandaki yazılar: $metinler');
}

Future<void> dokun(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump(const Duration(seconds: 1));
  final dugme = find.ancestor(
    of: f,
    matchRoot: true,
    matching: find.byWidgetPredicate((w) =>
        (w is GestureDetector && w.onTap != null) ||
        (w is InkWell && w.onTap != null) ||
        (w is ButtonStyleButton && w.onPressed != null)),
  );
  if (dugme.evaluate().isEmpty) {
    await t.tap(f, warnIfMissed: false);
  } else {
    var secilen = dugme.evaluate().first;
    var enDerin = -1;
    for (final e in dugme.evaluate()) {
      var derinlik = 0;
      e.visitAncestorElements((_) {
        derinlik++;
        return true;
      });
      if (derinlik > enDerin) {
        enDerin = derinlik;
        secilen = e;
      }
    }
    final w = secilen.widget;
    if (w is GestureDetector) {
      w.onTap!();
    } else if (w is InkWell) {
      w.onTap!();
    } else if (w is ButtonStyleButton) {
      w.onPressed!();
    }
  }
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await veritabaniniBaslat();
  });

  testWidgets('Kayıt: form doldurulur, doğrulama e-postası uyarısı çıkar', (t) async {
    await t.pumpWidget(const AkranUygulamasi());
    await bekle(t, find.textContaining('Kayıt olun'));
    await dokun(t, find.textContaining('Kayıt olun'));
    await bekle(t, find.byType(TextField));
    final alanlar = find.byType(TextField);
    await t.enterText(alanlar.at(0), 'Test Kullanici');
    await t.enterText(alanlar.at(1), kayitEposta);
    await t.enterText(alanlar.at(2), '05321112233');
    await t.enterText(alanlar.at(3), 'Deneme123');
    await t.enterText(alanlar.at(4), 'Deneme123');
    await dokun(t, find.text('Kayıt Ol').last);
    await bekle(t, find.text('E-postanızı doğrulayın'));
    await dokun(t, find.text('Tamam'));
    await bekle(t, find.text('Giriş Yap'));
  });

  testWidgets('Yanlış şifreyle giriş reddedilir', (t) async {
    await cikisYap();
    await t.pumpWidget(const AkranUygulamasi());
    await bekle(t, find.byType(TextField));
    await t.enterText(find.byType(TextField).at(0), 'musteri@akran.com');
    await t.enterText(find.byType(TextField).at(1), 'yanlis-sifre');
    await dokun(t, find.text('Giriş Yap').last);
    await bekle(t, find.text('E-posta veya şifre hatalı.'));
  });

  testWidgets('Giriş, webden alınan randevuyu görme, randevu alma ve iptal', (t) async {
    await t.pumpWidget(const AkranUygulamasi());
    await bekle(t, find.byType(TextField));
    await t.enterText(find.byType(TextField).at(0), 'musteri@akran.com');
    await t.enterText(find.byType(TextField).at(1), '123456');
    await dokun(t, find.text('Giriş Yap').last);
    await bekle(t, find.textContaining('Merhaba, Ali'));

    // Webden alınan randevu mobilde görünmeli
    await dokun(t, find.text('Randevularım'));
    await bekle(t, find.textContaining(webSaat));
    expect(find.textContaining(webSaat), findsWidgets);

    // Yeni randevu al
    await dokun(t, find.text('İşletmeler'));
    await bekle(t, find.text('Usta Berber Salonu'));
    await t.scrollUntilVisible(find.text('Makas Berber'), 300);
    await dokun(t, find.text('Makas Berber'));
    await bekle(t, find.text('Randevu Al'));
    await dokun(t, find.text('Randevu Al').first);
    await bekle(t, find.text('Randevuyu Onayla'));
    await bekle(t, find.byKey(ValueKey('tarih-$tarih')));
    await dokun(t, find.byKey(ValueKey('tarih-$tarih')));
    await bekle(t, find.byKey(ValueKey('saat-$mobilSaat')));

    // Webden alınan saat dolu görünmeli: dokununca "dolu" uyarısı çıkar
    await dokun(t, find.byKey(ValueKey('saat-$webSaat')));
    await bekle(t, find.textContaining('Bu saat dolu'));

    await dokun(t, find.byKey(ValueKey('saat-$mobilSaat')));
    await dokun(t, find.text('Randevuyu Onayla'));
    await bekle(t, find.text('Randevu talebiniz alındı'));
    await dokun(t, find.text('Tamam'));
    await bekle(t, find.textContaining(mobilSaat));

    // Webden alınan randevuyu mobilden iptal et
    final webKarti = find.ancestor(of: find.textContaining(webSaat).first, matching: find.byType(RandevuKarti));
    await dokun(t, find.descendant(of: webKarti, matching: find.text('İptal Et')));
    await bekle(t, find.text('Evet'));
    await dokun(t, find.text('Evet'));
    for (var i = 0; i < 80 && find.textContaining(webSaat).evaluate().isNotEmpty; i++) {
      await t.pump(const Duration(milliseconds: 250));
    }
    expect(find.textContaining(webSaat), findsNothing);
    expect(find.textContaining(mobilSaat), findsWidgets);
  });
}
