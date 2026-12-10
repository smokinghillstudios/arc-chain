import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'accessibility/accessibility_settings.dart';
import 'ads/ads_service.dart';
import 'audio/music.dart';
import 'audio/sfx.dart';
import 'controller/progress.dart';
import 'l10n/l10n.dart';
import 'l10n/locale_settings.dart';
import 'ui/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]));
  // O 1º frame só espera as preferências e o progresso (a splash decide a
  // visita diária com ele). O AdMob (que sobe WebView e serviços do Google,
  // pesado num aparelho modesto) fica pra depois da splash aparecer — como
  // no ARCO: ninguém precisa de anúncio nos primeiros segundos.
  await Progress.instance.load();
  Sfx.instance.enabled = await Progress.instance.loadSoundEnabled();
  Music.instance.enabled = await Progress.instance.loadMusicEnabled();
  AccessibilitySettings.instance.colorGlyphsEnabled =
      await Progress.instance.loadColorGlyphsEnabled();
  await LocaleSettings.load();
  runApp(const ArcChainApp());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Future<void>.delayed(
      const Duration(seconds: 3),
      () => unawaited(AdsService.instance.init()),
    );
  });
}

class ArcChainApp extends StatelessWidget {
  const ArcChainApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Língua escolhida no botão da splash (null = do aparelho).
    return ValueListenableBuilder<Locale?>(
      valueListenable: LocaleSettings.locale,
      builder: (context, locale, _) => MaterialApp(
        locale: locale,
        title: 'Arc Chain',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // Língua do aparelho quando houver tradução; senão, inglês.
        localeResolutionCallback: (device, supported) {
          if (device != null) {
            for (final l in supported) {
              if (l.languageCode == device.languageCode) return l;
            }
          }
          return const Locale('en');
        },
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF3F6A88),
          fontFamily: 'Nunito',
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
