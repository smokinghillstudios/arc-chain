// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get trophies => 'Trophies';

  @override
  String get settings => 'Settings';

  @override
  String get playAgain => 'Play again';

  @override
  String get tryAgain => 'Try again';

  @override
  String get language => 'Language';

  @override
  String get languageAuto => 'Automatic (device language)';

  @override
  String get resetProgress => 'Erase progress';

  @override
  String get resetTitle => 'Erase all progress?';

  @override
  String get resetMessage =>
      'Your levels, stars, trophies and settings will be erased. This can\'t be undone.';

  @override
  String get resetConfirm => 'Erase';

  @override
  String get resetDone => 'Progress erased';

  @override
  String get cancel => 'Cancel';

  @override
  String get help => 'Help';

  @override
  String get helpTitle => 'HELP';

  @override
  String get next => 'Next';

  @override
  String get cardBasicsTitle => 'How to play';

  @override
  String get cardBasicsText =>
      'Tap the tiles to flip their arcs and lead each color from its arrow to its asterisk.';

  @override
  String get cardStartTitle => 'Turn the arrow';

  @override
  String get cardStartText =>
      'Tap the arrow to change the direction the color leaves in.';

  @override
  String get cardWrapTitle => 'Edges connect';

  @override
  String get cardWrapText =>
      'Whatever leaves one side of the board comes back in on the opposite side.';

  @override
  String get cardMeetTitle => 'One color per arc';

  @override
  String get cardMeetText =>
      'Two colors can\'t share an arc: when they meet, they stop right there.';

  @override
  String get videoUnavailable =>
      'Video not available right now. Try again in a moment.';

  @override
  String get victory => 'VICTORY';

  @override
  String get defeat => 'DEFEAT';

  @override
  String watchForMoves(int n) {
    return 'Watch and get +$n moves';
  }

  @override
  String get pause => 'PAUSE';

  @override
  String get sound => 'Sound';

  @override
  String get music => 'Music';

  @override
  String get colorSymbols => 'Colors';

  @override
  String get restart => 'Restart';

  @override
  String get mapLabel => 'Map';

  @override
  String get play => 'Play';

  @override
  String get trophyRoomTitle => 'TROPHIES';

  @override
  String get moves => 'MOVES';

  @override
  String get objective => 'GOAL';

  @override
  String movesLeftA11y(int n) {
    return '$n moves left';
  }
}
