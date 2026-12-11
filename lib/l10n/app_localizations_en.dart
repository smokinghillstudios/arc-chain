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
  String get backToLevels => 'Back to level select';

  @override
  String get restartLevel => 'Restart level';

  @override
  String get soundOn => 'Turn sound on';

  @override
  String get soundOff => 'Turn sound off';

  @override
  String get musicOn => 'Turn music on';

  @override
  String get musicOff => 'Turn music off';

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
  String get colorGlyphsOn => 'Show color symbols';

  @override
  String get colorGlyphsOff => 'Hide color symbols';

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
}
