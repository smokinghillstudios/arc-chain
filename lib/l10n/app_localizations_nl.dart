// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get back => 'Terug';

  @override
  String get close => 'Sluiten';

  @override
  String get trophies => 'Trofeeën';

  @override
  String get settings => 'Instellingen';

  @override
  String get playAgain => 'Opnieuw spelen';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get language => 'Taal';

  @override
  String get languageAuto => 'Automatisch (taal van het apparaat)';

  @override
  String get resetProgress => 'Voortgang wissen';

  @override
  String get resetTitle => 'Alle voortgang wissen?';

  @override
  String get resetMessage =>
      'Je levels, sterren, trofeeën en instellingen worden gewist. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get resetConfirm => 'Wissen';

  @override
  String get resetDone => 'Voortgang gewist';

  @override
  String get cancel => 'Annuleren';

  @override
  String get help => 'Help';

  @override
  String get helpTitle => 'HELP';

  @override
  String get next => 'Volgende';

  @override
  String get cardBasicsTitle => 'Hoe speel je';

  @override
  String get cardBasicsText =>
      'Tik op de tegels om de bogen te draaien en leid elke kleur van de pijl naar het sterretje.';

  @override
  String get cardStartTitle => 'Draai de pijl';

  @override
  String get cardStartText =>
      'Tik op de pijl om de richting te veranderen waarin de kleur vertrekt.';

  @override
  String get cardWrapTitle => 'Randen zijn verbonden';

  @override
  String get cardWrapText =>
      'Wat aan één kant van het bord vertrekt, komt aan de overkant weer binnen.';

  @override
  String get cardMeetTitle => 'Eén kleur per boog';

  @override
  String get cardMeetText =>
      'Twee kleuren delen geen boog: als ze elkaar tegenkomen, stoppen ze daar.';

  @override
  String get videoUnavailable =>
      'Video nu niet beschikbaar. Probeer het zo meteen opnieuw.';

  @override
  String get victory => 'GEWONNEN';

  @override
  String get defeat => 'VERLOREN';

  @override
  String watchForMoves(int n) {
    return 'Kijk en krijg +$n zetten';
  }

  @override
  String get pause => 'PAUZE';

  @override
  String get sound => 'Geluid';

  @override
  String get music => 'Muziek';

  @override
  String get colorSymbols => 'Kleuren';

  @override
  String get restart => 'Opnieuw';

  @override
  String get mapLabel => 'Kaart';

  @override
  String get play => 'Spelen';

  @override
  String get trophyRoomTitle => 'TROFEEËN';

  @override
  String get moves => 'ZETTEN';

  @override
  String get objective => 'DOEL';

  @override
  String movesLeftA11y(int n) {
    return 'Nog $n zetten';
  }
}
