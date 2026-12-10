import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('tr'),
    Locale('vi'),
  ];

  /// Tooltip: voltar à tela anterior (mapa, sala de troféus).
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get back;

  /// Tooltip: fechar o menu de configurações.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// Tooltip do balão de troféus no mapa.
  ///
  /// In pt, this message translates to:
  /// **'Troféus'**
  String get trophies;

  /// Tooltip da engrenagem no HUD da partida.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settings;

  /// Tooltip na vitória: jogar a mesma fase de novo.
  ///
  /// In pt, this message translates to:
  /// **'Jogar novamente'**
  String get playAgain;

  /// Tooltip na derrota: recomeçar a fase.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get tryAgain;

  /// Tooltip: sair da partida e voltar ao mapa de fases.
  ///
  /// In pt, this message translates to:
  /// **'Voltar para seleção de fases'**
  String get backToLevels;

  /// Tooltip no menu de configurações: recomeçar a fase.
  ///
  /// In pt, this message translates to:
  /// **'Reiniciar a fase'**
  String get restartLevel;

  /// Tooltip do botão de som (desligado agora).
  ///
  /// In pt, this message translates to:
  /// **'Ligar som'**
  String get soundOn;

  /// Tooltip do botão de som (ligado agora).
  ///
  /// In pt, this message translates to:
  /// **'Desligar som'**
  String get soundOff;

  /// Tooltip do botão de música (desligada agora).
  ///
  /// In pt, this message translates to:
  /// **'Ligar música'**
  String get musicOn;

  /// Tooltip do botão de música (ligada agora).
  ///
  /// In pt, this message translates to:
  /// **'Desligar música'**
  String get musicOff;

  /// Botão de idioma na splash e título da lista de idiomas.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get language;

  /// Opção da lista: seguir o idioma do aparelho.
  ///
  /// In pt, this message translates to:
  /// **'Automático (idioma do aparelho)'**
  String get languageAuto;

  /// Tooltip do botão de apagar progresso na splash.
  ///
  /// In pt, this message translates to:
  /// **'Apagar progresso'**
  String get resetProgress;

  /// Título do diálogo de confirmação de apagar progresso.
  ///
  /// In pt, this message translates to:
  /// **'Apagar todo o progresso?'**
  String get resetTitle;

  /// Texto do diálogo: o que será apagado (sem desfazer).
  ///
  /// In pt, this message translates to:
  /// **'Suas fases, estrelas, troféus e configurações serão apagados. Isso não pode ser desfeito.'**
  String get resetMessage;

  /// Botão que confirma apagar o progresso.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get resetConfirm;

  /// Aviso (snackbar) depois de apagar o progresso.
  ///
  /// In pt, this message translates to:
  /// **'Progresso apagado'**
  String get resetDone;

  /// Botão de cancelar em diálogos.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'nl',
    'pl',
    'pt',
    'tr',
    'vi',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
