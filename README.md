# UniFlow

Flutter ve SQLite ile çevrimdışı öğrenci planlayıcı. Android hedeflidir.

## Kurulum
Orijinal projedeki Flutter/Dart sürümü ve Android SDK gereklidir (Dart ^3.14.0).
Android Studio ile bu klasörü açın veya terminalde:
```sh
flutter pub get
flutter analyze
flutter run
```
Android emülatörü seçin; Chrome desteklenmez. APK için `flutter build apk --release`.
APK: `build/app/outputs/flutter-apk/app-release.apk`.

## Özellikler
Ders CRUD, derse bağlı ödev/proje CRUD, tarih seçimi, tamamlanma ve filtreler,
aylık takvim, yaklaşan/geciken görevler ve ilerleme göstergeleri.
SQLite ilk açılışta oluşturulur; başlangıçta kayıt yoktur.
Ders silinince bağlı görevler de silinir (onay penceresi).
Veriler cihazda saklanır, sunucu veya hesap gerekmez.

## Mimari
`lib/models`: Ders ve Gorev modelleri.
`lib/database`: SQLite şeması ve CRUD.
`lib/screens`: Ana sayfa, dersler, görevler, takvim.
`lib/widgets`: Özet kartı.
Sekme değişiminde ekran yeniden oluşturularak güncel kayıtlar okunur.

## Kabul testi
1. Ders ekle, düzenle, ikinci ders ekle.
2. Her derse görev ekle; tarih ve tür seç.
3. Görev düzenle, tamamla, filtrele; ana sayfa sayılarını kontrol et.
4. Takvimde teslim gününü seç.
5. Uygulamayı kapat/aç; kayıtları kontrol et.
6. Bir dersi sil; bağlı görevlerin de silindiğini kontrol et.
7. Release APK oluştur ve sunum koşullarında dene.

Not: Bu paket hazırlanırken Flutter SDK erişimi olmadığından derleme ve cihaz
testleri yapılmamıştır. Teslimden önce yukarıdaki kontrolleri uygulayın.
