import 'package:flutter_test/flutter_test.dart';
import 'package:akran/yardimci.dart';

void main() {
  test('saat dakikaya ve geri çevrilir', () {
    expect(saatiDakikaya('09:30'), 570);
    expect(dakikayiSaate(570), '09:30');
  });

  test('bitiş saati hizmet süresine göre hesaplanır', () {
    expect(bitisSaati('10:00', 45), '10:45');
  });

  test('art arda gelen aralıklar çakışmaz', () {
    expect(aralikCakisiyor(600, 630, 630, 660), false);
    expect(aralikCakisiyor(600, 660, 630, 690), true);
  });

  test('aynı çalışanın dolu saati listede dolu görünür', () {
    final saatler = saatleriListele(
      calismaSaatleri: {'start': '09:00', 'end': '12:00', 'days': [0, 1, 2, 3, 4, 5, 6]},
      hizmetSuresi: 30,
      calisanId: 'e1',
      tarih: gunEkle(bugunAnahtari(), 3),
      randevular: [
        {
          'id': 'a1', 'employeeId': 'e1', 'date': gunEkle(bugunAnahtari(), 3),
          'startTime': '10:00', 'endTime': '10:30', 'status': 'approved',
        },
      ],
    );
    final dolu = saatler.firstWhere((s) => s['time'] == '10:00');
    expect(dolu['available'], false);
    expect(dolu['reason'], 'full');
    final bos = saatler.firstWhere((s) => s['time'] == '10:30');
    expect(bos['available'], true);
  });

  test('dolu saat için en yakın boş saatler önerilir', () {
    expect(alternatifSaatler(['09:00', '13:30', '14:30', '16:00'], '14:00', 2), ['13:30', '14:30']);
  });
}
