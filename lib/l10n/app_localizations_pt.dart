// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get back => 'Voltar';

  @override
  String get close => 'Fechar';

  @override
  String get trophies => 'Troféus';

  @override
  String get settings => 'Configurações';

  @override
  String get playAgain => 'Jogar novamente';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get backToLevels => 'Voltar para seleção de fases';

  @override
  String get restartLevel => 'Reiniciar a fase';

  @override
  String get soundOn => 'Ligar som';

  @override
  String get soundOff => 'Desligar som';

  @override
  String get musicOn => 'Ligar música';

  @override
  String get musicOff => 'Desligar música';

  @override
  String get language => 'Idioma';

  @override
  String get languageAuto => 'Automático (idioma do aparelho)';

  @override
  String get resetProgress => 'Apagar progresso';

  @override
  String get resetTitle => 'Apagar todo o progresso?';

  @override
  String get resetMessage =>
      'Suas fases, estrelas, troféus e configurações serão apagados. Isso não pode ser desfeito.';

  @override
  String get resetConfirm => 'Apagar';

  @override
  String get resetDone => 'Progresso apagado';

  @override
  String get cancel => 'Cancelar';

  @override
  String get colorGlyphsOn => 'Mostrar símbolos das cores';

  @override
  String get colorGlyphsOff => 'Esconder símbolos das cores';

  @override
  String get help => 'Ajuda';

  @override
  String get helpTitle => 'AJUDA';

  @override
  String get next => 'Próximo';

  @override
  String get cardBasicsTitle => 'Como jogar';

  @override
  String get cardBasicsText =>
      'Toque nas peças para girar os arcos e levar cada cor da seta até o asterisco.';

  @override
  String get cardStartTitle => 'Gire a seta';

  @override
  String get cardStartText =>
      'Toque na seta para mudar a direção em que a cor sai.';

  @override
  String get cardWrapTitle => 'As bordas se ligam';

  @override
  String get cardWrapText =>
      'O que sai por um lado do tabuleiro entra pelo lado oposto.';

  @override
  String get cardMeetTitle => 'Uma cor por arco';

  @override
  String get cardMeetText =>
      'Duas cores não passam pelo mesmo arco: quando se encontram, param ali.';

  @override
  String get videoUnavailable =>
      'Vídeo indisponível agora. Tente de novo em instantes.';
}
