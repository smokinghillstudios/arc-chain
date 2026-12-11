// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get back => 'Volver';

  @override
  String get close => 'Cerrar';

  @override
  String get trophies => 'Trofeos';

  @override
  String get settings => 'Ajustes';

  @override
  String get playAgain => 'Jugar otra vez';

  @override
  String get tryAgain => 'Intentar de nuevo';

  @override
  String get language => 'Idioma';

  @override
  String get languageAuto => 'Automático (idioma del dispositivo)';

  @override
  String get resetProgress => 'Borrar progreso';

  @override
  String get resetTitle => '¿Borrar todo el progreso?';

  @override
  String get resetMessage =>
      'Se borrarán tus niveles, estrellas, trofeos y ajustes. Esto no se puede deshacer.';

  @override
  String get resetConfirm => 'Borrar';

  @override
  String get resetDone => 'Progreso borrado';

  @override
  String get cancel => 'Cancelar';

  @override
  String get help => 'Ayuda';

  @override
  String get helpTitle => 'AYUDA';

  @override
  String get next => 'Siguiente';

  @override
  String get cardBasicsTitle => 'Cómo jugar';

  @override
  String get cardBasicsText =>
      'Toca las piezas para girar los arcos y llevar cada color de su flecha a su asterisco.';

  @override
  String get cardStartTitle => 'Gira la flecha';

  @override
  String get cardStartText =>
      'Toca la flecha para cambiar la dirección en que sale el color.';

  @override
  String get cardWrapTitle => 'Los bordes se conectan';

  @override
  String get cardWrapText =>
      'Lo que sale por un lado del tablero entra por el lado opuesto.';

  @override
  String get cardMeetTitle => 'Un color por arco';

  @override
  String get cardMeetText =>
      'Dos colores no pueden compartir un arco: cuando se encuentran, se detienen ahí.';

  @override
  String get videoUnavailable =>
      'Video no disponible ahora. Inténtalo de nuevo en un momento.';

  @override
  String get victory => 'VICTORIA';

  @override
  String get defeat => 'DERROTA';

  @override
  String watchForMoves(int n) {
    return 'Mira y gana +$n jugadas';
  }

  @override
  String get pause => 'PAUSA';

  @override
  String get sound => 'Sonido';

  @override
  String get music => 'Música';

  @override
  String get colorSymbols => 'Colores';

  @override
  String get restart => 'Reiniciar';

  @override
  String get mapLabel => 'Mapa';

  @override
  String get play => 'Jugar';

  @override
  String get trophyRoomTitle => 'TROFEOS';

  @override
  String get moves => 'JUGADAS';

  @override
  String get objective => 'OBJETIVO';

  @override
  String movesLeftA11y(int n) {
    return 'Quedan $n jugadas';
  }
}
