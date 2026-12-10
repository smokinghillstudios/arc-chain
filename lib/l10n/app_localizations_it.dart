// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get back => 'Indietro';

  @override
  String get close => 'Chiudi';

  @override
  String get trophies => 'Trofei';

  @override
  String get settings => 'Impostazioni';

  @override
  String get playAgain => 'Gioca ancora';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get backToLevels => 'Torna alla selezione dei livelli';

  @override
  String get restartLevel => 'Ricomincia il livello';

  @override
  String get soundOn => 'Attiva suono';

  @override
  String get soundOff => 'Disattiva suono';

  @override
  String get musicOn => 'Attiva musica';

  @override
  String get musicOff => 'Disattiva musica';

  @override
  String get language => 'Lingua';

  @override
  String get languageAuto => 'Automatica (lingua del dispositivo)';

  @override
  String get resetProgress => 'Cancella progressi';

  @override
  String get resetTitle => 'Cancellare tutti i progressi?';

  @override
  String get resetMessage =>
      'Livelli, stelle, trofei e impostazioni verranno cancellati. Non si può annullare.';

  @override
  String get resetConfirm => 'Cancella';

  @override
  String get resetDone => 'Progressi cancellati';

  @override
  String get cancel => 'Annulla';
}
