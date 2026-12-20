# AKRAN – Mobil Uygulama (Flutter)

Berber, kuaför ve güzellik salonu gibi işletmelerden randevu alınmasını ve işletmelerin randevularını yönetmesini sağlayan Android ve iOS uygulamasıdır.

## Kullanılan teknolojiler
- Flutter ve Dart
- Supabase (PostgreSQL, Auth, RLS): web sitesiyle ortak veritabanı

## Özellikler
- Kayıt olma ve giriş yapma (e-posta doğrulaması gerekir)
- İşletmeleri listeleme, çalışan/tarih/saat seçerek randevu alma ve iptal etme
- İşletme sahibi: randevuları onaylama/iptal, hizmet ve çalışma saatleri
- Web sitesinde alınan randevu burada, buradan alınan randevu web sitesinde görünür
- Aynı çalışan için çakışan randevu veritabanı tarafından engellenir

Demo hesaplar (şifre: 123456): `musteri@akran.com`, `isletme@akran.com`

## Çalıştırma
```bash
flutter pub get
flutter run
```

## İmzalı APK
GitHub Actions'ta `ANAHTAR_BASE64` ve `ANAHTAR_SIFRESI` secret değerleri tanımlıysa APK release anahtarıyla imzalanır. Anahtar dosyası depoda tutulmaz.
