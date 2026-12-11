// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get back => 'Zurück';

  @override
  String get close => 'Schließen';

  @override
  String get trophies => 'Trophäen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get playAgain => 'Nochmal';

  @override
  String get tryAgain => 'Nochmal versuchen';

  @override
  String get language => 'Sprache';

  @override
  String get languageAuto => 'Automatisch (Gerätesprache)';

  @override
  String get resetProgress => 'Fortschritt löschen';

  @override
  String get resetTitle => 'Gesamten Fortschritt löschen?';

  @override
  String get resetMessage =>
      'Deine Level, Sterne, Trophäen und Einstellungen werden gelöscht. Das kann nicht rückgängig gemacht werden.';

  @override
  String get resetConfirm => 'Löschen';

  @override
  String get resetDone => 'Fortschritt gelöscht';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get help => 'Hilfe';

  @override
  String get helpTitle => 'HILFE';

  @override
  String get next => 'Weiter';

  @override
  String get cardBasicsTitle => 'So wird gespielt';

  @override
  String get cardBasicsText =>
      'Tippe auf die Felder, um die Bögen zu drehen, und führe jede Farbe vom Pfeil zum Sternchen.';

  @override
  String get cardStartTitle => 'Pfeil drehen';

  @override
  String get cardStartText =>
      'Tippe auf den Pfeil, um die Richtung zu ändern, in die die Farbe startet.';

  @override
  String get cardWrapTitle => 'Ränder sind verbunden';

  @override
  String get cardWrapText =>
      'Was das Brett auf einer Seite verlässt, kommt auf der gegenüberliegenden Seite wieder herein.';

  @override
  String get cardMeetTitle => 'Eine Farbe pro Bogen';

  @override
  String get cardMeetText =>
      'Zwei Farben teilen sich keinen Bogen: Wenn sie sich treffen, bleiben sie dort stehen.';

  @override
  String get videoUnavailable =>
      'Video gerade nicht verfügbar. Versuche es gleich noch einmal.';

  @override
  String get victory => 'SIEG';

  @override
  String get defeat => 'NIEDERLAGE';

  @override
  String watchForMoves(int n) {
    return 'Video ansehen: +$n Züge';
  }

  @override
  String get pause => 'PAUSE';

  @override
  String get sound => 'Ton';

  @override
  String get music => 'Musik';

  @override
  String get colorSymbols => 'Farben';

  @override
  String get restart => 'Neu starten';

  @override
  String get mapLabel => 'Karte';

  @override
  String get play => 'Spielen';

  @override
  String get trophyRoomTitle => 'TROPHÄEN';

  @override
  String get moves => 'ZÜGE';

  @override
  String get objective => 'ZIEL';

  @override
  String movesLeftA11y(int n) {
    return 'Noch $n Züge';
  }
}
