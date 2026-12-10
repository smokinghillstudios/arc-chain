import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/engine.dart';
import '../board/board_painter.dart';

/// Um card do tutorial: mini tabuleiro roteirizado (desenhado pelo mesmo
/// [BoardPainter] da partida e resolvido pelas mesmas regras de
/// [resolveChains]), com no máximo um toque. Os roteiros foram validados num
/// simulador das regras (ver o teste "cenas do tutorial"): antes do toque a
/// cena falha do jeito pretendido; depois, tudo conecta.
class TutorialCardDef {
  final String id;

  /// Grade, uma String por linha ('A', 'B', 'D'; o que estiver nas casas de
  /// início/fim é ignorado).
  final List<String> grid;

  /// (início, fim, direção inicial da seta) de cada cadeia.
  final List<(Pos, Pos, int)> chains;

  /// Toque da cena: célula A/B a trocar, ou o início de uma cadeia (gira a
  /// seta). `null` = cena sem toque (só mostra a cadeia andando).
  final Pos? tap;

  const TutorialCardDef(this.id, this.grid, this.chains, {this.tap});
}

/// Todos os cards, na ordem em que aparecem na Ajuda (?).
const List<TutorialCardDef> kTutorialCards = [
  // A peça do alto está virada pro lado errado: um toque e a cor chega.
  TutorialCardDef(
    'basics',
    ['AAAA', 'AABA', 'BDBB'],
    [(Pos(1, 0), Pos(1, 3), 1)],
    tap: Pos(0, 2),
  ),
  // A seta aponta pra cima: um toque e ela vira pra direita.
  TutorialCardDef(
    'start',
    ['DADB', 'ADDA', 'DDDA'],
    [(Pos(1, 0), Pos(1, 3), 0)],
    tap: Pos(1, 0),
  ),
  // A cor sai pela direita e entra pela esquerda até o asterisco.
  TutorialCardDef(
    'wrap',
    ['ABDD', 'AADD', 'DAAA'],
    [(Pos(1, 1), Pos(1, 0), 1)],
  ),
  // O amarelo esbarra na seta azul e o azul fica bloqueado; um toque e os
  // dois seguem cada um pro seu asterisco.
  TutorialCardDef(
    'meet',
    ['ADBA', 'BABA', 'DDAD'],
    [(Pos(0, 0), Pos(1, 1), 1), (Pos(1, 3), Pos(2, 2), 3)],
    tap: Pos(1, 2),
  ),
];

TutorialCardDef? tutorialCardById(String id) {
  for (final c in kTutorialCards) {
    if (c.id == id) return c;
  }
  return null;
}

/// Cards que fazem sentido ao abrir a fase [levelId] (com [chains]
/// cadeias), em ordem de prioridade — o 1º ainda não visto aparece sozinho.
List<String> tutorialCardsForLevel(int levelId, int chains) => [
      if (levelId == 1) 'basics',
      if (levelId == 2) 'start',
      if (chains >= 2) 'meet',
      if (levelId >= 4) 'wrap',
    ];

GameBoard _boardFor(TutorialCardDef def, {required bool afterTap}) {
  final grid = [for (final row in def.grid) row.split('')];
  final chains = <Chain>[
    for (var i = 0; i < def.chains.length; i++)
      Chain(
        start: def.chains[i].$1,
        end: def.chains[i].$2,
        color: chainColors[i],
        path: const [],
        startDir: def.chains[i].$3,
      ),
  ];
  final tap = def.tap;
  if (afterTap && tap != null) {
    final startIdx = chains.indexWhere((c) => c.start == tap);
    if (startIdx >= 0) {
      chains[startIdx].startDir = (chains[startIdx].startDir + 1) % 4;
    } else {
      final t = grid[tap.r][tap.c];
      grid[tap.r][tap.c] = t == 'A' ? 'B' : 'A';
    }
  }
  return GameBoard.custom(
    rows: grid.length,
    cols: grid.first.length,
    grid: grid,
    chains: chains,
  );
}

/// Linha do tempo de um card (segundos): pausa, a cadeia anda passo a
/// passo (0,1s por traço, como na partida), a mão toca, o trecho que mudou
/// anda de novo, pausa com tudo aceso — e repete.
class TutorialScene {
  final TutorialCardDef def;
  final GameBoard before;
  final GameBoard after;

  static const double step = 0.1;
  static const double t0 = 0.5;

  late final double tapT;
  late final double duration;

  TutorialScene(this.def)
      : before = _boardFor(def, afterTap: false),
        after = _boardFor(def, afterTap: true) {
    _init();
  }

  late final List<ChainResolution> _rb = resolveChains(before);
  late final List<ChainResolution> _ra = resolveChains(after);
  late final List<int> _prefix = [
    for (var i = 0; i < def.chains.length; i++) _commonPrefix(i),
  ];

  int _commonPrefix(int i) {
    final a = _rb[i].steps, b = _ra[i].steps;
    var n = 0;
    while (n < a.length && n < b.length && a[n] == b[n]) {
      n++;
    }
    return n;
  }

  void _init() {
    final longestBefore = _rb.map((r) => r.steps.length).fold(0, math.max);
    if (def.tap == null) {
      tapT = double.infinity;
      duration = t0 + longestBefore * step + 1.8;
      return;
    }
    tapT = t0 + longestBefore * step + 0.9;
    var longestSuffix = 0;
    for (var i = 0; i < def.chains.length; i++) {
      longestSuffix =
          math.max(longestSuffix, _ra[i].steps.length - _prefix[i]);
    }
    duration = tapT + 0.15 + longestSuffix * step + 1.6;
  }

  bool get _hasTap => def.tap != null;

  /// Tabuleiro e arcos acesos no instante [t].
  (GameBoard, Map<String, List<ActiveArc>>) stateAt(double t) {
    final afterTap = _hasTap && t >= tapT;
    final board = afterTap ? after : before;
    final res = afterTap ? _ra : _rb;
    final lit = <String, List<ActiveArc>>{};
    for (var i = 0; i < board.chains.length; i++) {
      final steps = res[i].steps;
      final int shown;
      if (afterTap) {
        final extra = ((t - tapT - 0.15) / step).floor() + 1;
        shown = (_prefix[i] + math.max<int>(0, extra)).clamp(0, steps.length);
      } else {
        shown = (((t - t0) / step).floor() + 1).clamp(0, steps.length);
      }
      for (final s in steps.take(shown)) {
        (lit[s.key] ??= []).add(ActiveArc(s.idx, board.chains[i].color));
      }
      board.chains[i].success = res[i].success && shown == steps.length;
    }
    return (board, lit);
  }

  /// Mão do toque: (escala, opacidade) no instante [t], ou null fora dele.
  (double, double)? handAt(double t) {
    if (!_hasTap) return null;
    final d = t - tapT;
    if (d < -0.7 || d > 0.5) return null;
    if (d < -0.5) return (1.0, (d + 0.7) / 0.2);
    if (d < -0.25) return (1.0, 1.0);
    if (d < 0) return (1.0 - 0.18 * (d + 0.25) / 0.25, 1.0);
    if (d < 0.2) return (0.82 + 0.18 * d / 0.2, 1.0);
    if (d < 0.3) return (1.0, 1.0);
    return (1.0, 1 - (d - 0.3) / 0.2);
  }
}

/// Animação em loop de um card (só desenho, sem texto).
class TutorialCardView extends StatefulWidget {
  final TutorialCardDef def;
  const TutorialCardView({super.key, required this.def});

  @override
  State<TutorialCardView> createState() => _TutorialCardViewState();
}

class _TutorialCardViewState extends State<TutorialCardView>
    with SingleTickerProviderStateMixin {
  late final TutorialScene _scene = TutorialScene(widget.def);
  late final AnimationController _ctl = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (_scene.duration * 1000).round()),
  )..repeat();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _scene.before.rows, cols = _scene.before.cols;
    return Center(
      child: AspectRatio(
        aspectRatio: cols / rows,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4A7695), Color(0xFF345875)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AnimatedBuilder(
              animation: _ctl,
              builder: (context, _) {
                final t = _ctl.value * _scene.duration;
                // Fade curto nas pontas do loop pro recomeço não "piscar".
                final edge = (t < .25
                        ? t / .25
                        : (t > _scene.duration - .25
                            ? (_scene.duration - t) / .25
                            : 1.0))
                    .clamp(0.0, 1.0);
                return Opacity(
                  opacity: edge,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _ScenePainter(_scene, t),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final TutorialScene scene;
  final double t;
  _ScenePainter(this.scene, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final (board, lit) = scene.stateAt(t);
    BoardPainter(
      board: board,
      highlighted: lit,
      repaint: const AlwaysStoppedAnimation(0),
    ).paint(canvas, size);

    final hand = scene.handAt(t);
    final tap = scene.def.tap;
    if (hand == null || tap == null) return;
    final (scale, opacity) = hand;
    final cell = size.width / board.cols;
    final fontSize = cell * 0.62;
    final tp = TextPainter(
      text: TextSpan(
        text: '👆',
        style: TextStyle(fontSize: fontSize, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Ponta do dedo (~32%, 8% da caixa do emoji) no centro da célula.
    final tip = Offset((tap.c + 0.5) * cell, (tap.r + 0.5) * cell);
    // Emoji colorido ignora a cor do texto: a transparência vai na camada.
    canvas.saveLayer(
      null,
      Paint()..color = Color.fromRGBO(0, 0, 0, opacity.clamp(0.0, 1.0)),
    );
    canvas.translate(tip.dx, tip.dy);
    canvas.scale(scale);
    canvas.translate(-fontSize * 0.32, -fontSize * 0.08);
    tp.paint(canvas, Offset.zero);
    canvas.restore();
    tp.dispose();
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.t != t;
}
