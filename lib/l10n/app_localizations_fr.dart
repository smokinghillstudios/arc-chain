// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get back => 'Retour';

  @override
  String get close => 'Fermer';

  @override
  String get trophies => 'Trophées';

  @override
  String get settings => 'Paramètres';

  @override
  String get playAgain => 'Rejouer';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get backToLevels => 'Retour à la sélection des niveaux';

  @override
  String get restartLevel => 'Recommencer le niveau';

  @override
  String get soundOn => 'Activer le son';

  @override
  String get soundOff => 'Couper le son';

  @override
  String get musicOn => 'Activer la musique';

  @override
  String get musicOff => 'Couper la musique';

  @override
  String get language => 'Langue';

  @override
  String get languageAuto => 'Automatique (langue de l\'appareil)';

  @override
  String get resetProgress => 'Effacer la progression';

  @override
  String get resetTitle => 'Effacer toute la progression ?';

  @override
  String get resetMessage =>
      'Vos niveaux, étoiles, trophées et paramètres seront effacés. Cette action est irréversible.';

  @override
  String get resetConfirm => 'Effacer';

  @override
  String get resetDone => 'Progression effacée';

  @override
  String get cancel => 'Annuler';

  @override
  String get colorGlyphsOn => 'Afficher les symboles de couleur';

  @override
  String get colorGlyphsOff => 'Masquer les symboles de couleur';

  @override
  String get help => 'Aide';

  @override
  String get helpTitle => 'AIDE';

  @override
  String get next => 'Suivant';

  @override
  String get cardBasicsTitle => 'Comment jouer';

  @override
  String get cardBasicsText =>
      'Touchez les pièces pour tourner les arcs et mener chaque couleur de sa flèche à son astérisque.';

  @override
  String get cardStartTitle => 'Tournez la flèche';

  @override
  String get cardStartText =>
      'Touchez la flèche pour changer la direction de départ de la couleur.';

  @override
  String get cardWrapTitle => 'Les bords se rejoignent';

  @override
  String get cardWrapText =>
      'Ce qui sort d\'un côté du plateau rentre par le côté opposé.';

  @override
  String get cardMeetTitle => 'Une couleur par arc';

  @override
  String get cardMeetText =>
      'Deux couleurs ne partagent pas un arc : quand elles se rencontrent, elles s\'arrêtent là.';

  @override
  String get videoUnavailable =>
      'Vidéo indisponible pour le moment. Réessayez dans un instant.';
}
