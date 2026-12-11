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

  @override
  String get help => 'Aiuto';

  @override
  String get helpTitle => 'AIUTO';

  @override
  String get next => 'Avanti';

  @override
  String get cardBasicsTitle => 'Come si gioca';

  @override
  String get cardBasicsText =>
      'Tocca le tessere per girare gli archi e portare ogni colore dalla freccia all\'asterisco.';

  @override
  String get cardStartTitle => 'Ruota la freccia';

  @override
  String get cardStartText =>
      'Tocca la freccia per cambiare la direzione da cui parte il colore.';

  @override
  String get cardWrapTitle => 'I bordi si collegano';

  @override
  String get cardWrapText =>
      'Ciò che esce da un lato del tabellone rientra dal lato opposto.';

  @override
  String get cardMeetTitle => 'Un colore per arco';

  @override
  String get cardMeetText =>
      'Due colori non condividono un arco: quando si incontrano, si fermano lì.';

  @override
  String get videoUnavailable => 'Video non disponibile ora. Riprova tra poco.';

  @override
  String get victory => 'VITTORIA';

  @override
  String get defeat => 'SCONFITTA';

  @override
  String watchForMoves(int n) {
    return 'Guarda e ottieni +$n mosse';
  }

  @override
  String get pause => 'PAUSA';

  @override
  String get sound => 'Suono';

  @override
  String get music => 'Musica';

  @override
  String get colorSymbols => 'Colori';

  @override
  String get restart => 'Ricomincia';

  @override
  String get mapLabel => 'Mappa';

  @override
  String get play => 'Gioca';

  @override
  String get trophyRoomTitle => 'TROFEI';

  @override
  String get moves => 'MOSSE';

  @override
  String get objective => 'OBIETTIVO';

  @override
  String movesLeftA11y(int n) {
    return '$n mosse rimaste';
  }
}
