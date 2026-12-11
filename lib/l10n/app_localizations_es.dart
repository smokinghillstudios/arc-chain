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
  String get backToLevels => 'Volver a la selección de niveles';

  @override
  String get restartLevel => 'Reiniciar nivel';

  @override
  String get soundOn => 'Activar sonido';

  @override
  String get soundOff => 'Desactivar sonido';

  @override
  String get musicOn => 'Activar música';

  @override
  String get musicOff => 'Desactivar música';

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
  String get colorGlyphsOn => 'Mostrar símbolos de color';

  @override
  String get colorGlyphsOff => 'Ocultar símbolos de color';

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
}
