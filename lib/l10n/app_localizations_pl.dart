// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get back => 'Wstecz';

  @override
  String get close => 'Zamknij';

  @override
  String get trophies => 'Trofea';

  @override
  String get settings => 'Ustawienia';

  @override
  String get playAgain => 'Zagraj ponownie';

  @override
  String get tryAgain => 'Spróbuj ponownie';

  @override
  String get backToLevels => 'Powrót do wyboru poziomów';

  @override
  String get restartLevel => 'Zacznij poziom od nowa';

  @override
  String get soundOn => 'Włącz dźwięk';

  @override
  String get soundOff => 'Wyłącz dźwięk';

  @override
  String get musicOn => 'Włącz muzykę';

  @override
  String get musicOff => 'Wyłącz muzykę';

  @override
  String get language => 'Język';

  @override
  String get languageAuto => 'Automatycznie (język urządzenia)';

  @override
  String get resetProgress => 'Usuń postęp';

  @override
  String get resetTitle => 'Usunąć cały postęp?';

  @override
  String get resetMessage =>
      'Twoje poziomy, gwiazdki, trofea i ustawienia zostaną usunięte. Tego nie da się cofnąć.';

  @override
  String get resetConfirm => 'Usuń';

  @override
  String get resetDone => 'Postęp usunięty';

  @override
  String get cancel => 'Anuluj';

  @override
  String get colorGlyphsOn => 'Pokaż symbole kolorów';

  @override
  String get colorGlyphsOff => 'Ukryj symbole kolorów';

  @override
  String get help => 'Pomoc';

  @override
  String get helpTitle => 'POMOC';

  @override
  String get next => 'Dalej';

  @override
  String get cardBasicsTitle => 'Jak grać';

  @override
  String get cardBasicsText =>
      'Dotykaj płytek, aby obracać łuki i doprowadzić każdy kolor od strzałki do gwiazdki.';

  @override
  String get cardStartTitle => 'Obróć strzałkę';

  @override
  String get cardStartText =>
      'Dotknij strzałki, aby zmienić kierunek, w którym wychodzi kolor.';

  @override
  String get cardWrapTitle => 'Krawędzie się łączą';

  @override
  String get cardWrapText =>
      'To, co wyjdzie z jednej strony planszy, wraca po przeciwnej stronie.';

  @override
  String get cardMeetTitle => 'Jeden kolor na łuk';

  @override
  String get cardMeetText =>
      'Dwa kolory nie dzielą jednego łuku: gdy się spotkają, zatrzymują się w tym miejscu.';

  @override
  String get videoUnavailable =>
      'Wideo jest teraz niedostępne. Spróbuj ponownie za chwilę.';
}
