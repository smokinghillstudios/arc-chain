import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../accessibility/accessibility_settings.dart';
import '../../ads/ads_service.dart';
import '../../audio/music.dart';
import '../../audio/sfx.dart';
import '../../controller/progress.dart';
import '../../controller/trophy_service.dart';
import '../../core/engine.dart';
import '../board/board_painter.dart';
import '../board/hint_hand.dart';
import '../widgets/app_background.dart';
import '../widgets/hud_top.dart';
import '../overlays/game_dialogs.dart';
import '../tutorial/tutorial_card_dialog.dart';

const int animDelayMs = 100;

class _RepaintNotifier extends ChangeNotifier {
  void tick() => notifyListeners();
}

class GameScreen extends StatefulWidget {
  final LevelDef level;
  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late LevelDef _level;
  late GameBoard _board;

  final Map<String, List<ActiveArc>> _highlighted = {};
  final List<Particle> _particles = [];

  /// Repinta só o tabuleiro (arcos acesos mudaram fora de um setState).
  final _repaint = _RepaintNotifier();

  /// Repinta só a camada de confete — o tabuleiro (com os brilhos em blur,
  /// caros de rasterizar) não é repintado a cada quadro da explosão.
  final _particleRepaint = _RepaintNotifier();
  final _rng = math.Random();

  int _flipCount = 0;

  /// Um "run id" por cadeia — permite reanimar só o trecho alterado de UMA
  /// cadeia sem cancelar as caminhadas em andamento das outras.
  List<int> _chainRunIds = [];

  /// Último caminho resolvido de cada cadeia (ver `resolveChains`) — usado
  /// pra comparar com o novo caminho a cada toque e reanimar só o trecho
  /// que de fato mudou.
  List<List<ChainStep>> _chainSteps = [];
  bool _boardLocked = false;
  int _stars = 0;
  bool _showNext = false;

  /// Toques extras ganhos por vídeo premiado.
  int _extraTaps = 0;

  /// Verdadeiro se o jogador aceitou o vídeo de toques extra nesta mesma
  /// tentativa — vitória depois disso conta pro troféu `comeback`. Zerado
  /// a cada tentativa nova (`_startLevel`/`_resetBoard`), não persistido.
  bool _usedVideoThisAttempt = false;

  /// Dica por inatividade (porte do ARCO): a 1ª da fase depois de
  /// [_hintDelayFirst] parado, as seguintes depois de [_hintDelayLater].
  static const _hintDelayFirst = Duration(seconds: 5);
  static const _hintDelayLater = Duration(seconds: 10);
  Timer? _hintTimer;
  Pos? _hint;
  bool _hintShownThisLevel = false;

  /// Incrementado a cada tentativa nova — callbacks atrasados (derrota,
  /// contagem do +5, vitória) de uma tentativa anterior se descartam.
  int _attempt = 0;

  /// Banner do topo (espaço reservado mesmo enquanto carrega).
  BannerAd? _banner;
  bool _bannerRequested = false;

  /// Só roda enquanto há confete no ar (ver [_spawnConfetti]/[_onTick]) —
  /// parado, o tabuleiro não gasta CPU/GPU repintando quadro a quadro.
  late final Ticker _ticker;

  int get _maxTaps => _board.maxTaps + _extraTaps;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _level = widget.level;
    _startLevel(_level);
    Music.instance.play(MusicTrack.game);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBanner();
      _maybeShowTutorial();
    });
  }

  @override
  void dispose() {
    // Cancela todas as caminhadas pendentes.
    for (var i = 0; i < _chainRunIds.length; i++) {
      _chainRunIds[i]++;
    }
    _hintTimer?.cancel();
    _ticker.dispose();
    _repaint.dispose();
    _particleRepaint.dispose();
    _banner?.dispose();
    // De volta ao menu: retoma a trilha dos menus.
    Music.instance.play(MusicTrack.map);
    super.dispose();
  }

  /// Card do tutorial da fase (1ª vez) — a dica espera ele fechar.
  Future<void> _maybeShowTutorial() async {
    _hintTimer?.cancel();
    await maybeShowTutorialForLevel(context, _level.id, _level.chains);
    if (mounted) _touchHintTimer();
  }

  /// Banner adaptativo ancorado, dimensionado pela largura da tela
  /// (mesmo padrão do ARCO).
  Future<void> _loadBanner() async {
    if (!AdsService.instance.adsAvailable || _bannerRequested || !mounted) {
      return;
    }
    _bannerRequested = true;
    try {
      final width = MediaQuery.sizeOf(context).width.truncate();
      final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width) ??
          AdSize.banner;
      final banner = BannerAd(
        adUnitId: kAdMobBannerUnitId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (mounted) {
              setState(() => _banner = ad as BannerAd);
            } else {
              ad.dispose();
            }
          },
          onAdFailedToLoad: (ad, _) => ad.dispose(),
        ),
      );
      await banner.load();
    } catch (_) {
      // SDK indisponível: o espaço reservado fica vazio.
    }
  }

  void _onTick(Duration elapsed) {
    _updateParticles();
    _particleRepaint.tick();
    if (_particles.isEmpty) _ticker.stop();
  }

  void _startLevel(LevelDef level) {
    _level = level;
    _board = GameBoard.generate(level);
    _chainRunIds = List.filled(_board.chains.length, 0);
    _flipCount = 0;
    _boardLocked = false;
    _stars = 0;
    _showNext = false;
    _extraTaps = 0;
    _usedVideoThisAttempt = false;
    _attempt++;
    _highlighted.clear();
    _particles.clear();
    Sfx.instance.start();
    if (mounted) setState(() {});
    _runAllChains();
    _hintShownThisLevel = false;
    _touchHintTimer();
  }

  /// Recomeça a contagem da dica (qualquer toque, nova tentativa…) e apaga
  /// a que estiver na tela. Sem contagem com o tabuleiro travado/vencido.
  void _touchHintTimer() {
    _hintTimer?.cancel();
    if (_hint != null && mounted) setState(() => _hint = null);
    if (_boardLocked || _showNext) return;
    _hintTimer = Timer(
      _hintShownThisLevel ? _hintDelayLater : _hintDelayFirst,
      _showHint,
    );
  }

  /// Primeiro toque do caminho mais curto da 1ª cadeia ainda não
  /// conectada — sem mexer nas células das que já conectaram.
  void _showHint() {
    if (!mounted || _boardLocked || _showNext) return;
    final frozen = <String>{
      for (var i = 0; i < _board.chains.length; i++)
        if (_board.chains[i].success)
          for (final s in _chainSteps[i]) s.key,
    };
    for (var i = 0; i < _board.chains.length; i++) {
      if (_board.chains[i].success) continue;
      final tap = _board.hintTapForChain(i, frozenCells: frozen);
      if (tap != null) {
        setState(() {
          _hint = tap;
          _hintShownThisLevel = true;
        });
        return;
      }
    }
  }

  // ── Partículas (confete ao conectar) ──

  void _spawnConfetti(double px, double py) {
    const colors = [
      Color(0xFFF1C40F),
      Color(0xFF7FB56A),
      Color(0xFFE74C3C),
      Color(0xFF4A7FA5),
      Color(0xFFF5F0E8),
    ];
    for (var i = 0; i < 32; i++) {
      final angle = _rng.nextDouble() * math.pi * 2;
      final speed = 1.5 + _rng.nextDouble() * 3.5;
      _particles.add(Particle(
        x: px,
        y: py,
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed - 1.5,
        life: 40 + _rng.nextDouble() * 20,
        maxLife: 60,
        color: colors[_rng.nextInt(colors.length)],
        size: 2 + _rng.nextDouble() * 3,
      ));
    }
    if (!_ticker.isActive) _ticker.start();
  }

  void _updateParticles() {
    for (var i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.x += p.vx;
      p.y += p.vy;
      p.vy += 0.12;
      p.life--;
      if (p.life <= 0) _particles.removeAt(i);
    }
  }

  // ── Fluxo das cadeias ──
  //
  // As cadeias são resolvidas em conjunto e de forma determinística: cada
  // toque recalcula o caminho de TODAS elas do zero (síncrono, sem
  // animação) contra um mapa de "reivindicações" (`claims`) compartilhado —
  // a primeira cadeia (em ordem de índice) a alcançar um traço (célula,
  // idx) fica dona dele; qualquer outra cadeia que chegaria a precisar do
  // mesmo traço simplesmente PARA ali (bloqueio no encontro, nunca duas
  // cores no mesmo traço). Isso substitui o antigo modelo de caminhada
  // independente por cadeia (que permitia duas cadeias "compartilharem" um
  // traço e exigia um heurístico frágil de "quais cadeias um toque afeta").
  //
  // Cada caminho resolvido fica guardado em `_chainSteps`; a cada novo
  // toque, o caminho novo é comparado com o antigo por prefixo comum — só o
  // trecho que de fato mudou (dali em diante) é apagado e reanimado, o
  // resto permanece exatamente como estava.

  void _runAllChains() {
    _highlighted.clear();
    for (final ch in _board.chains) {
      ch.success = false;
    }
    _chainSteps = List.filled(_board.chains.length, const <ChainStep>[]);
    if (mounted) setState(() {});
    _reresolveAndAnimate();
  }

  /// Recalcula o caminho de TODAS as cadeias do zero — mudar uma única
  /// célula pode afetar qualquer cadeia, não só as que hoje passam por ela
  /// (uma colisão nova ou desfeita em outro ponto do tabuleiro muda quem
  /// para onde) — e reanima só o trecho de cada cadeia que de fato mudou.
  /// Retorna se o tabuleiro resultante está resolvido (todas conectam) —
  /// já é sabido aqui, antes da animação terminar.
  bool _reresolveAndAnimate() {
    final resolutions = resolveChains(_board);
    for (var i = 0; i < _board.chains.length; i++) {
      final ch = _board.chains[i];
      final oldSteps = _chainSteps[i];
      final newSteps = resolutions[i].steps;

      var common = 0;
      while (common < oldSteps.length &&
          common < newSteps.length &&
          oldSteps[common] == newSteps[common]) {
        common++;
      }
      if (common == oldSteps.length && common == newSteps.length) {
        continue; // caminho desta cadeia não mudou nada
      }

      for (var j = common; j < oldSteps.length; j++) {
        final arcs = _highlighted[oldSteps[j].key];
        if (arcs == null) continue;
        arcs.removeWhere(
            (a) => a.idx == oldSteps[j].idx && a.color == ch.color);
        if (arcs.isEmpty) _highlighted.remove(oldSteps[j].key);
      }

      ch.success = false;
      _chainRunIds[i]++;
      _animateChain(i, _chainRunIds[i], resolutions[i].steps,
          resolutions[i].success, fromStepIndex: common);
    }
    _chainSteps = [for (final r in resolutions) r.steps];
    if (mounted) setState(() {});
    return resolutions.every((r) => r.success);
  }

  /// Acende, com o mesmo atraso animado de sempre, os passos de [steps] a
  /// partir de [fromStepIndex] (os anteriores já estão acesos e continuam
  /// como estão). Ao fim, se [success], marca a cadeia como conectada.
  Future<void> _animateChain(int chainIdx, int myRun, List<ChainStep> steps,
      bool success,
      {required int fromStepIndex}) async {
    final ch = _board.chains[chainIdx];

    for (var i = fromStepIndex; i < steps.length; i++) {
      if (myRun != _chainRunIds[chainIdx] || !mounted) return;

      final step = steps[i];
      final existing = _highlighted[step.key];
      if (existing != null) {
        existing.add(ActiveArc(step.idx, ch.color));
      } else {
        _highlighted[step.key] = [ActiveArc(step.idx, ch.color)];
      }
      _repaint.tick();

      await Future.delayed(const Duration(milliseconds: animDelayMs));
      if (myRun != _chainRunIds[chainIdx] || !mounted) return;
    }

    if (success) {
      ch.success = true;
      Sfx.instance.chainDone();
      _spawnConfetti(
          ch.end.c * kCell + kCell / 2, ch.end.r * kCell + kCell / 2);
      if (_board.chains.every((c) => c.success)) _onLevelComplete();
      if (mounted) setState(() {});
    }
  }

  int _computeStars() {
    if (_flipCount <= _board.minTaps) return 3;
    if (_flipCount <=
        _board.minTaps + (_board.maxTaps - _board.minTaps) * 0.5) {
      return 2;
    }
    return 1;
  }

  Future<void> _onLevelComplete() async {
    _stars = _computeStars();
    _showNext = true; // bloqueia novos toques no tabuleiro
    _touchHintTimer();
    Sfx.instance.win();
    if (mounted) setState(() {});

    // "De primeira" (troféu `flawless`): 1ª vez que esta fase é concluída
    // e nunca foi perdida antes — checado ANTES de atualizar `best` e
    // `everLost` abaixo.
    final isFirstClear = Progress.instance.best[_level.id] == null;
    final wasFlawless = !Progress.instance.everLost.contains(_level.id);

    final prev = Progress.instance.best[_level.id] ?? 0;
    if (_stars > prev) {
      Progress.instance.best[_level.id] = _stars;
      await Progress.instance.save();
    }
    if (isFirstClear && wasFlawless) {
      Progress.instance.flawlessFirstClears++;
      await Progress.instance.saveFlawlessFirstClears();
    }
    Progress.instance.everLost.remove(_level.id);
    unawaited(Progress.instance.saveEverLost());
    if (_usedVideoThisAttempt) {
      Progress.instance.comebackWins++;
      await Progress.instance.saveComebackWins();
    }

    // Deixa o confete brilhar antes do diálogo de vitória.
    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted || !_showNext) return; // fase reiniciada nesse meio tempo
    final action = await showVictoryDialog(
      context,
      stars: _stars,
      resolveTrophies: checkAndPersistTrophies,
    );
    if (!mounted) return;
    switch (action) {
      case VictoryAction.retry:
        _resetBoard(); // mesma fase, sem passar pelo mapa
      case VictoryAction.menu:
      case null:
        // Volta ao mapa (como no ARCO) — é lá que o pedágio de vídeo entre
        // grupos de 5 fases fica clicável.
        Navigator.of(context).pop();
    }
  }

  // ── Interação ──

  void _onBoardTap(Offset local, double cellPx) {
    if (_boardLocked || _showNext || _flipCount >= _maxTaps) return;
    final c = (local.dx / cellPx).floor();
    final r = (local.dy / cellPx).floor();
    if (r < 0 || r >= _board.rows || c < 0 || c >= _board.cols) return;

    final isEndCell =
        _board.chains.any((ch) => ch.end.r == r && ch.end.c == c);
    if (isEndCell) return;

    var startChainIdx = -1;
    for (var i = 0; i < _board.chains.length; i++) {
      if (_board.chains[i].start.r == r && _board.chains[i].start.c == c) {
        startChainIdx = i;
        break;
      }
    }

    if (startChainIdx != -1) {
      final startChain = _board.chains[startChainIdx];
      startChain.startDir = (startChain.startDir + 1) % 4;
    } else {
      final type = _board.grid[r][c];
      if (type == 'A') {
        _board.grid[r][c] = 'B';
      } else if (type == 'B') {
        _board.grid[r][c] = 'A';
      } else {
        return;
      }
    }

    Sfx.instance.tap();
    _flipCount++;
    final solved = _reresolveAndAnimate();
    // A resolução é síncrona: já se sabe aqui se o último toque venceu,
    // sem depender de quanto tempo a animação do trecho novo vai levar.
    // Toque final vencedor segue normal até `_onLevelComplete`; os toques
    // seguintes já são barrados pelo `_flipCount >= _maxTaps` acima.
    if (_flipCount >= _maxTaps && !solved) {
      _boardLocked = true;
      Sfx.instance.lose();
      final attempt = _attempt;
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (attempt == _attempt) _offerExtraTaps();
      });
    }
    setState(() {});
    _touchHintTimer();
  }

  /// Toques esgotados: diálogo único de derrota com oferta de vídeo
  /// (+[kDefeatExtraTaps] toques) e as ações tentar de novo / voltar ao
  /// mapa — espelhando o `_DefeatDialog` do ARCO.
  Future<void> _offerExtraTaps() async {
    if (!mounted || !_boardLocked || _showNext) return;

    // Derrota confirmada (o toque final não salvou a fase) — conta pro
    // troféu `flawless`: se essa fase vier a ser vencida, não vai ser "de
    // primeira" (ver `_onLevelComplete`).
    Progress.instance.everLost.add(_level.id);
    unawaited(Progress.instance.saveEverLost());

    unawaited(Sfx.instance.preloadExtraTapCount(kDefeatExtraTaps));
    final action = await showDefeatDialog(context);
    if (!mounted) return;
    switch (action) {
      case DefeatAction.continueWithVideo:
        _usedVideoThisAttempt = true;
        unawaited(_grantExtraTapsAnimated());
      case DefeatAction.retry:
        _resetBoard();
      case DefeatAction.menu:
      case null:
        Navigator.of(context).pop();
    }
  }

  /// Concede os [kDefeatExtraTaps] toques do vídeo um de cada vez — o
  /// contador de toques restantes do HUD sobe de 1 em 1, devagar, em vez de
  /// pular direto pro valor final. O tabuleiro só destrava (ainda
  /// apagado/travado, como durante a derrota) quando a contagem termina.
  Future<void> _grantExtraTapsAnimated() async {
    final attempt = _attempt;
    final base = _extraTaps;
    const stepDelay = Duration(milliseconds: 330);
    for (var i = 1; i <= kDefeatExtraTaps; i++) {
      await Future.delayed(stepDelay);
      if (!mounted || attempt != _attempt) return;
      setState(() => _extraTaps = base + i);
      Sfx.instance.extraTap(i, kDefeatExtraTaps);
    }
    if (!mounted || attempt != _attempt) return;
    setState(() => _boardLocked = false);
    _touchHintTimer();
  }

  void _resetBoard() {
    _board.reset();
    _flipCount = 0;
    _boardLocked = false;
    _stars = 0;
    _showNext = false;
    _extraTaps = 0;
    _usedVideoThisAttempt = false;
    _attempt++;
    setState(() {});
    _runAllChains();
    _touchHintTimer();
  }

  /// Configurações (engrenagem do HUD): reiniciar, voltar, som e música.
  Future<void> _openSettings() async {
    final action = await showSettingsDialog(
      context,
      soundEnabled: Sfx.instance.enabled,
      musicEnabled: Music.instance.enabled,
      onToggleSound: (value) {
        Sfx.instance.enabled = value;
        Progress.instance.saveSoundEnabled(value);
      },
      onToggleMusic: (value) {
        Music.instance.enabled = value;
        Progress.instance.saveMusicEnabled(value);
      },
      colorGlyphsEnabled: AccessibilitySettings.instance.colorGlyphsEnabled,
      onToggleColorGlyphs: (value) {
        setState(() => AccessibilitySettings.instance.colorGlyphsEnabled = value);
        Progress.instance.saveColorGlyphsEnabled(value);
      },
    );
    if (!mounted) return;
    switch (action) {
      case SettingsAction.resetLevel:
        _resetBoard();
      case SettingsAction.backToMap:
        Navigator.of(context).pop();
      case null:
        break;
    }
  }

  // ── UI ──

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Espaço superior reservado ao banner (AdMob) — mantém a altura
              // mesmo antes do anúncio carregar para o tabuleiro não pular.
              SizedBox(
                height: (_banner?.size.height ?? 50).toDouble(),
                child: _banner == null
                    ? const SizedBox.shrink()
                    : Center(
                        child: SizedBox(
                          width: _banner!.size.width.toDouble(),
                          height: _banner!.size.height.toDouble(),
                          child: AdWidget(ad: _banner!),
                        ),
                      ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Altura reservada ao HUD (~72) + espaçamentos.
                    const reserved = 72.0 + 12.0 + 24.0;
                    final rows = _board.rows;
                    final cols = _board.cols;
                    // Célula quadrada: o menor dos dois limites (largura e
                    // altura disponíveis) decide o tamanho — fases mais
                    // altas que largas usam a altura da tela em vez de
                    // ficarem espremidas num quadrado.
                    final cellPx = [
                      (constraints.maxWidth - 32) / cols,
                      (constraints.maxHeight - reserved) / rows,
                      70.0, // teto: fases pequenas não viram células gigantes
                    ].reduce((a, b) => a < b ? a : b);
                    final boardWidth = cols * cellPx;
                    final boardHeight = rows * cellPx;
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RepaintBoundary(
                            child: HudTop(
                              width: boardWidth,
                              remaining: _maxTaps - _flipCount,
                              level: _level,
                              onSettings: _openSettings,
                              showGlyphs: AccessibilitySettings
                                  .instance.colorGlyphsEnabled,
                            ),
                          ),
                          const SizedBox(height: 12),
                          RepaintBoundary(
                            child: _buildBoard(boardWidth, boardHeight, cellPx),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoard(double boardWidth, double boardHeight, double cellPx) {
    return AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: _boardLocked ? 0.45 : 1.0,
          child: Container(
            width: boardWidth,
            height: boardHeight,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4A7695), Color(0xFF345875)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    offset: const Offset(0, 10)),
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    offset: const Offset(0, 16),
                    blurRadius: 30),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: GestureDetector(
                onTapDown: (d) => _onBoardTap(d.localPosition, cellPx),
                child: Stack(
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        size: Size(boardWidth, boardHeight),
                        painter: BoardPainter(
                          board: _board,
                          highlighted: _highlighted,
                          repaint: _repaint,
                          showGlyphs: AccessibilitySettings
                              .instance.colorGlyphsEnabled,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: ParticlePainter(
                              particles: _particles,
                              cols: _board.cols,
                              repaint: _particleRepaint,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_hint != null)
                      HintHand(
                        center: Offset((_hint!.c + 0.5) * cellPx,
                            (_hint!.r + 0.5) * cellPx),
                        cellPx: cellPx,
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
  }
}
