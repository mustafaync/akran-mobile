# AKRAN – Mobil Uygulama (Flutter)

## Proje amacı
Berber, kuaför ve güzellik salonu gibi randevuyla çalışan işletmelerden kolayca randevu alınmasını ve işletmelerin randevularını yönetmesini sağlayan Android ve iOS uygulamasıdır.

## Kullanılan teknolojiler
- Flutter ve Dart
- shared_preferences (verilerin telefonda saklanması)
- crypto (şifrelerin SHA-256 ile özetlenmesi)

## Temel özellikler
- Giriş yapma ve kayıt olma
- İşletmeleri arama, kategoriye göre filtreleme, işletme detayı
- Çalışan, tarih ve saat seçerek randevu alma (dolu saatler seçilemez, en yakın boş saatler önerilir)
- Randevularım listesi ve randevu iptali
- İşletme sahibi: gelen randevuları onaylama/iptal, günlük takvim, hizmet ekleme/düzenleme/silme, çalışma saatleri

Not: Şu an ortak bir sunucu bulunmadığı için veriler test amaçlı örnek verilerle telefonda saklanır; web sitesiyle veri paylaşımı yoktur.

Demo hesaplar (şifre: 123456): `musteri@akran.com`, `isletme@akran.com`

## Çalıştırma adımları
```bash
flutter pub get
flutter run
```
APK için: `flutter build apk --release` (iOS derlemesi macOS ve Xcode gerektirir).
