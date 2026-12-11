// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get back => 'Geri';

  @override
  String get close => 'Kapat';

  @override
  String get trophies => 'Kupalar';

  @override
  String get settings => 'Ayarlar';

  @override
  String get playAgain => 'Tekrar oyna';

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get language => 'Dil';

  @override
  String get languageAuto => 'Otomatik (cihaz dili)';

  @override
  String get resetProgress => 'İlerlemeyi sil';

  @override
  String get resetTitle => 'Tüm ilerleme silinsin mi?';

  @override
  String get resetMessage =>
      'Bölümlerin, yıldızların, kupaların ve ayarların silinecek. Bu işlem geri alınamaz.';

  @override
  String get resetConfirm => 'Sil';

  @override
  String get resetDone => 'İlerleme silindi';

  @override
  String get cancel => 'İptal';

  @override
  String get help => 'Yardım';

  @override
  String get helpTitle => 'YARDIM';

  @override
  String get next => 'İleri';

  @override
  String get cardBasicsTitle => 'Nasıl oynanır';

  @override
  String get cardBasicsText =>
      'Yayları çevirmek için taşlara dokun ve her rengi okundan yıldızına ulaştır.';

  @override
  String get cardStartTitle => 'Oku çevir';

  @override
  String get cardStartText => 'Rengin çıktığı yönü değiştirmek için oka dokun.';

  @override
  String get cardWrapTitle => 'Kenarlar birleşir';

  @override
  String get cardWrapText =>
      'Tahtanın bir yanından çıkan karşı yandan geri girer.';

  @override
  String get cardMeetTitle => 'Her yaya bir renk';

  @override
  String get cardMeetText =>
      'İki renk aynı yayı paylaşamaz: karşılaştıklarında orada dururlar.';

  @override
  String get videoUnavailable =>
      'Video şu anda kullanılamıyor. Birazdan tekrar dene.';

  @override
  String get victory => 'ZAFER';

  @override
  String get defeat => 'YENİLGİ';

  @override
  String watchForMoves(int n) {
    return 'İzle, +$n hamle kazan';
  }

  @override
  String get pause => 'DURAKLAT';

  @override
  String get sound => 'Ses';

  @override
  String get music => 'Müzik';

  @override
  String get colorSymbols => 'Renkler';

  @override
  String get restart => 'Yeniden başlat';

  @override
  String get mapLabel => 'Harita';

  @override
  String get play => 'Oyna';

  @override
  String get trophyRoomTitle => 'KUPALAR';

  @override
  String get moves => 'HAMLE';

  @override
  String get objective => 'HEDEF';

  @override
  String movesLeftA11y(int n) {
    return '$n hamle kaldı';
  }
}
