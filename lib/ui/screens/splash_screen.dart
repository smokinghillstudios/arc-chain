import 'package:flutter/material.dart';

import '../../accessibility/accessibility_settings.dart';
import '../../audio/music.dart';
import '../../audio/sfx.dart';
import '../../controller/progress.dart';
import '../../l10n/l10n.dart';
import '../../l10n/locale_settings.dart';
import '../theme.dart';
import 'daily_visit_screen.dart';
import 'level_map_screen.dart';

/// Versão exibida na splash — mantida manualmente em sincronia com
/// `version:` no pubspec.yaml (sem pacote de version info só por isto).
const kAppVersion = '1.0.0';

/// Tela de título — fundo claro, tipografia espaçada e o próprio ícone
/// do app (o mesmo que aparece na tela inicial do aparelho) como logo.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Trilha dos menus (segue tocando na seleção de fases).
    Music.instance.play(MusicTrack.map);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paper,
      // SizedBox.expand: o body do Scaffold recebe constraints soltas e a
      // Column encolheria para a largura do filho mais largo (desalinhada).
      body: SafeArea(
        child: SizedBox.expand(
          child: Column(
            children: [
              // Apagar progresso (esquerda) e idioma (direita).
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => _confirmReset(context),
                      tooltip: context.l10n.resetProgress,
                      icon: Icon(
                        Icons.delete_sweep_rounded,
                        size: 26,
                        color: ink.withValues(alpha: 0.55),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _chooseLanguage(context),
                      tooltip: context.l10n.language,
                      icon: Icon(
                        Icons.language_rounded,
                        size: 26,
                        color: ink.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 5),
              // Logo: o próprio ícone do app, igual ao da tela inicial do
              // aparelho — mesma imagem usada por flutter_launcher_icons.
              ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: Image.asset(
                  'assets/icon/icon.png',
                  width: 176,
                  height: 176,
                  // O PNG é 1024×1024 (~4 MB decodificado); decodifica só
                  // no tamanho exibido — a splash fica na pilha por baixo do
                  // mapa o jogo todo.
                  cacheWidth: (176 * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'ARC CHAIN',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 6,
                  height: 1.05,
                  color: ink.withValues(alpha: 0.92),
                ),
              ),
              const Spacer(flex: 3),
              // Mesmo círculo preto com seta branca do ARCO (splash e CTA
              // genérico de "continuar" nos diálogos de jogo).
              Material(
                color: ink,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () {
                    // Visita diária só na 1ª abertura de um novo dia civil
                    // — o resto do dia vai direto pro mapa.
                    final isNewDay =
                        Progress.instance.lastVisitDate !=
                        dailyDateStr(DateTime.now());
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => isNewDay
                            ? const DailyVisitScreen()
                            : const LevelMapScreen(),
                      ),
                    );
                  },
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 26,
                      color: paper,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.play,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const Spacer(flex: 3),
              Text(
                'v$kAppVersion',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: inkMuted,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lista de idiomas: automático + as línguas traduzidas, cada uma no próprio
/// idioma. A escolha vale na hora e fica gravada (`LocaleSettings`).
Future<void> _chooseLanguage(BuildContext context) {
  final current = LocaleSettings.locale.value?.languageCode;
  Widget option(String label, String? code) => ListTile(
    title: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
    ),
    trailing: current == code
        ? const Icon(Icons.check_rounded, color: ink)
        : null,
    onTap: () {
      LocaleSettings.set(code == null ? null : Locale(code));
      Navigator.of(context).pop();
    },
  );
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              ctx.l10n.language,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: ink,
              ),
            ),
            const SizedBox(height: 6),
            option(ctx.l10n.languageAuto, null),
            for (final e in LocaleSettings.nativeNames.entries)
              option(e.value, e.key),
          ],
        ),
      ),
    ),
  );
}

/// Apaga todo o progresso e preferências (instalação nova) depois de
/// confirmar, e devolve os singletons em memória aos padrões.
Future<void> _confirmReset(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    // Cores da splash (o tema do app é escuro, o diálogo padrão destoaria).
    builder: (ctx) => AlertDialog(
      backgroundColor: paper,
      title: Text(
        ctx.l10n.resetTitle,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      content: Text(
        ctx.l10n.resetMessage,
        style: TextStyle(
          fontSize: 15,
          height: 1.4,
          color: ink.withValues(alpha: 0.75),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          style: TextButton.styleFrom(
            foregroundColor: ink.withValues(alpha: 0.6),
          ),
          child: Text(ctx.l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: TextButton.styleFrom(foregroundColor: defeatRed),
          child: Text(
            ctx.l10n.resetConfirm,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
  if (ok != true) return;
  await Progress.instance.resetAll();
  Sfx.instance.enabled = true;
  Music.instance.enabled = true;
  AccessibilitySettings.instance.colorGlyphsEnabled = false;
  LocaleSettings.locale.value = null;
  if (!context.mounted) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(context.l10n.resetDone)));
}
