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
}
