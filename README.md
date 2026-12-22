# Aracım

**BÖRÜ** grubunun BST3007 Mobil Uygulama Geliştirme dersi için hazırladığı Flutter projesi.

Araç sahibi bakım ve onarım geçmişini tek yerde tutar. Aylık giderler yalnızca ödenen tutarlardan hesaplanır. Her aracın kayıtları ayrıdır.

## Grup adı ve ekip üyeleri

**Grup adı** BÖRÜ  
**Mobil uygulama** Aracım

| Üye | GitHub | Planlanan dal | Görev ve modüller |
| --- | --- | --- | --- |
| Muhammed Nurullah Kaya | [@NurullahKayaa](https://github.com/NurullahKayaa) | `feat/garaj-bakim` | Ana sayfa, araç seçimi, kayıt formları, bakım uyarıları ve gezinme. `main.dart`, `home.dart`, `garage_screen.dart`, `maintenance.dart`, `editor.dart` |
| Emre Oğlakcı | [@hellshines](https://github.com/hellshines) | `feat/ariza-gider` | Arıza durumları, aylık giderler, veri modeli ve yerel kayıt. `faults.dart`, `expenses.dart`, `garage.dart`, `storage.dart` |

Ortak geliştirme dalı `main`. Her üye kendi değişikliklerini kendi hesabıyla kaydeder. Ekran geçişleri ve testler ortak sorumluluktur.

## Uygulama ekranları

| Ana sayfa | Bakım | Arızalar |
| --- | --- | --- |
| ![Ana sayfa](docs/home.png) | ![Bakım](docs/service.png) | ![Arızalar](docs/fault.png) |

Görseller, Aracım’ın örnek verilerle hazırlanan etkileşimli önizlemesinden alınmıştır.

## Kurulum ve çalıştırma

Bilgisayarda [Flutter SDK](https://docs.flutter.dev/get-started/install), Android için ayrıca Android SDK, JDK 17 ve bir emülatör veya bağlı cihaz gerekir. Proje kökünde, pubspec.yaml ile aynı klasörde terminal açın.

```sh
flutter doctor
flutter pub get
flutter analyze
flutter test
flutter devices
```

Chrome ile Flutter uygulamasını çalıştırmak için

```sh
flutter run -d chrome
```

Android cihazda denemek için aşağıdaki komutta CIHAZ_KIMLIGI yerine flutter devices çıktısındaki kimliği yazın.

```sh
flutter run -d CIHAZ_KIMLIGI
```

Android hata ayıklama paketi oluşturmak için

```sh
flutter build apk --debug
```

İlk kurulum ve bağımlılıkların indirilmesi internet erişimi gerektirir. Kullanılan SDK ile gelen Gradle başlatma dosyaları Flutter araçları tarafından hazırlanır. Derleme çıktıları, yerel SDK yolları ve özel anahtarlar sürüm kontrolüne eklenmez.

## İlk deneme

1. Ana ekrandaki Golf örnek araçtır. Garaj sekmesinden yeni araç eklendiğinde boş kayıtlarla açılır. Araçlar arasında geçmek için ilgili satıra dokunun.
2. Bakım bölümünde hava filtresini seçin. Örnek araçta 125.400 km ile 125.800 km arasındaki fark 400 km’dir. Garajdan kilometreyi değiştirip uyarıyı izleyin.
3. Arızalar bölümünde klima kaydını açın. Önce Serviste olarak kaydedin. Ardından Onarıldı durumunu, onarım tarihini ve gerçek tutarı girin. Giderlerde yalnızca son ödeme yer alır.
4. Giderler bölümünde ay oklarını deneyin. Yakıt kaydına litre eklerseniz detayda litre fiyatını görebilirsiniz.
5. Zil simgesinden araç muayenesi veya sigorta tarihi ekleyin. Uygulamayı tekrar açtığınızda ilgili araçtaki kayıtları kontrol edin.

## Kapsam

- Araç ekleme, düzenleme, fotoğraf seçme, kilometre güncelleme ve birden fazla araç arasından seçim.
- Bakım türüne göre son kayıt, kilometre veya takvim eşiği ve geçmiş. Kalan mesafe 500 km veya kalan süre 30 gün ve altındaysa uyarı görünür. Eşiğe ulaşılması, geçilmesi ve yaklaşılması ayrı durumlardır. Aralıkları araç sahibi girer.
- Açık, serviste ve onarılmış arızalar. Ödenen tutar, onarım tarihiyle ilgili aya yazılır. Bakım ödemesi işlem ayına gider. Kaynak kayıt değişince toplam yeniden hesaplanır.
- Tarih hatırlatıcıları ve araç geçmişi. Uyarılar uygulama içinde görünür. Sistem bildirimi ve fatura eki bu aşamaya dahil değildir.

## Kodun düzeni ve veri

- `lib/main.dart` uygulamayı başlatır ve beş sekmeyi yönetir.
- `lib/screens/` ekranları, `lib/widgets/` tekrar kullanılan bileşenleri içerir.
- `lib/models/garage.dart` araç, kayıt ve garaj modelleri ile hesapları içerir. Tutarlar kuruş cinsinden tam sayı tutulur.
- `lib/services/` ilk açılış örneklerini ve kayıt işlemlerini yönetir. Android için SQLite (sqflite), web için shared_preferences kullanılır. Küçük veri kümesi tek JSON belgesi olarak saklanır. Tarayıcı verilerini temizlemek yerel kaydı da siler.
- `test/` tutar, tarih, bakım, araç ayrımı ve ekran geçişi senaryolarını içerir.

Sonraki aşamada [NHTSA vPIC](https://vpic.nhtsa.dot.gov/api/) REST servisiyle marka ve model önerileri planlanmaktadır. Katalogda bulunmayan araçlar için elle giriş korunacaktır. Mevcut sürümde marka ve model elle girilir. Kullanıcının plakası, fotoğrafı veya servis notları bir servise gönderilmez.

## Kaynaklar ve geliştirme desteği

[Flutter](https://flutter.dev/), [Dart](https://dart.dev/), [sqflite](https://pub.dev/packages/sqflite), [shared_preferences](https://pub.dev/packages/shared_preferences) ve [image_picker](https://pub.dev/packages/image_picker) kullanılmıştır. Ekran planı, ilk kaynak kod ve test taslakları OpenAI ChatGPT / Codex desteğiyle hazırlanmıştır. Örnek araç ve işlem bilgileri kurgusaldır.

Proje geliştiricisi: Emre Oğlakcı 
Proje geliştiricisi: Muhammed Nurullah Kaya
