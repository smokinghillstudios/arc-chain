import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/engine.dart';
import '../widgets/color_glyph.dart';

/// Tamanho de célula de referência (o canvas é escalado para o widget).
const double kCell = 46;

const colorArc = Color(0xFF3A5F7A);

class ActiveArc {
  final int idx;
  final Color color;
  ActiveArc(this.idx, this.color);
}

class Particle {
  double x, y, vx, vy, life;
  final double maxLife, size;
  final Color color;
  Particle(
      {required this.x,
      required this.y,
      required this.vx,
      required this.vy,
      required this.life,
      required this.maxLife,
      required this.color,
      required this.size});
}

class _ArcDef {
  final bool straight;
  final bool split;
  final double cx, cy, sa, ea;
  final double x1, y1, x2, y2, x3, y3, x4, y4;
  const _ArcDef.arc(this.cx, this.cy, this.sa, this.ea)
      : straight = false,
        split = false,
        x1 = 0, y1 = 0, x2 = 0, y2 = 0, x3 = 0, y3 = 0, x4 = 0, y4 = 0;
  const _ArcDef.line(this.x1, this.y1, this.x2, this.y2)
      : straight = true,
        split = false,
        cx = 0, cy = 0, sa = 0, ea = 0,
        x3 = 0, y3 = 0, x4 = 0, y4 = 0;
  const _ArcDef.splitLine(
      this.x1, this.y1, this.x2, this.y2, this.x3, this.y3, this.x4, this.y4)
      : straight = true,
        split = true,
        cx = 0, cy = 0, sa = 0, ea = 0;
}

Map<String, List<_ArcDef>> _arcDefs(double s) {
  final mid = s / 2;
  return {
    'A': [
      _ArcDef.arc(0, 0, 0, math.pi / 2),
      _ArcDef.arc(s, s, math.pi, 3 * math.pi / 2),
    ],
    'B': [
      _ArcDef.arc(s, 0, math.pi / 2, math.pi),
      _ArcDef.arc(0, s, 3 * math.pi / 2, 2 * math.pi),
    ],
    'D': [
      _ArcDef.line(0, mid, s, mid),
      _ArcDef.splitLine(mid, 0, mid, mid * 0.72, mid, mid * 1.28, mid, s),
    ],
  };
}

/// Geometria dos arcos — constante (kCell é fixo), calculada uma vez só em
/// vez de por célula a cada quadro.
final Map<String, List<_ArcDef>> _kArcDefs = _arcDefs(kCell);

/// Ladrilho de fundo das células comuns, em coordenadas locais da célula
/// (desenhado com `translate`) — o gradiente vira um shader único,
/// reaproveitado por todas as células, em vez de um novo por célula/quadro.
final RRect _kTileRRect = RRect.fromRectAndRadius(
    const Rect.fromLTWH(2, 2, kCell - 4, kCell - 4), const Radius.circular(9));
final Paint _kRotatableTileFill = Paint()
  ..shader = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFDF8), Color(0xFFE7DFCE)],
  ).createShader(_kTileRRect.outerRect);
final Paint _kFixedTileFill = Paint()
  ..shader = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF0EBDF), Color(0xFFDBD2C0)],
  ).createShader(_kTileRRect.outerRect);
final Paint _kTileStroke = Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = 1
  ..color = const Color(0xFF3A5F7A).withValues(alpha: 0.12);
final Paint _kNeutralArc = Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = kCell * 0.14
  ..strokeCap = StrokeCap.round
  ..color = colorArc;

class BoardPainter extends CustomPainter {
  final GameBoard board;
  final Map<String, List<ActiveArc>> highlighted;

  /// Símbolo da cor no canto dos inícios/fins (acessibilidade).
  final bool showGlyphs;

  BoardPainter({
    required this.board,
    required this.highlighted,
    required Listenable repaint,
    this.showGlyphs = false,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final rows = board.rows;
    final cols = board.cols;
    // Um único fator de escala (as células continuam quadradas — senão os
    // arcos, desenhados como círculos de verdade, ficariam ovais); quem
    // decide o tamanho retangular real do canvas é o chamador.
    final scale = size.width / (cols * kCell);
    canvas.save();
    canvas.scale(scale);

    final startInfo = {for (final ch in board.chains) ch.start.key: ch};
    final endInfo = {for (final ch in board.chains) ch.end.key: ch};

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final px = c * kCell, py = r * kCell;
        final type = board.grid[r][c];
        final isRotatable = type == 'A' || type == 'B';
        final key = '$r,$c';
        final startCh = startInfo[key];
        final endCh = endInfo[key];
        final connected = endCh?.success ?? false;

        if (startCh != null || endCh != null) {
          final rrect = RRect.fromRectAndRadius(
              Rect.fromLTWH(px + 2, py + 2, kCell - 4, kCell - 4),
              const Radius.circular(9));
          final baseColor = startCh?.color ?? endCh!.color;
          final fill = connected
              ? baseColor.withValues(alpha: 0.55)
              : baseColor.withValues(alpha: startCh != null ? 0.35 : 0.22);
          canvas.drawRRect(rrect, Paint()..color = fill);
          if (connected) {
            // Acende a célula de chegada — anel brilhante marcando a
            // cadeia como completa, além do asterisco (ver _drawEndMarker).
            canvas.drawRRect(
                rrect,
                Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = kCell * 0.06
                  ..color = baseColor
                  ..maskFilter =
                      MaskFilter.blur(BlurStyle.normal, kCell * 0.08));
          }
        } else {
          canvas.save();
          canvas.translate(px, py);
          canvas.drawRRect(_kTileRRect,
              isRotatable ? _kRotatableTileFill : _kFixedTileFill);
          canvas.drawRRect(_kTileRRect, _kTileStroke);
          canvas.restore();
        }

        if (endCh != null) {
          _drawEndMarker(canvas, px, py, endCh.color, lit: connected);
        } else if (startCh != null) {
          _drawDirArrow(canvas, px, py, startCh.startDir, startCh.color);
        }
        final marker = startCh ?? endCh;
        if (marker != null) {
          if (showGlyphs) {
            paintColorGlyph(
              canvas,
              Offset(px + kCell * 0.24, py + kCell * 0.24),
              kCell * 0.085,
              board.chains.indexOf(marker),
            );
          }
        } else {
          _drawCellArcs(canvas, px, py, type, highlighted[key] ?? const []);
        }
      }
    }

    canvas.restore();
  }

  void _drawCellArcs(
      Canvas canvas, double px, double py, String type, List<ActiveArc> active) {
    const s = kCell;
    final mid = s / 2;
    final defs = _kArcDefs[type]!;
    final drawOrder = type == 'D' ? [1, 0] : [0, 1];

    for (final i in drawOrder) {
      final a = defs[i];
      // No máximo uma cadeia acende um traço por vez — encontros entre
      // cadeias diferentes as param antes de chegar aqui (ver
      // `resolveChains` no engine), então nunca há disputa de cor.
      final matches = [for (final x in active) if (x.idx == i) x];

      final path = Path();
      if (a.straight) {
        path.moveTo(px + a.x1, py + a.y1);
        path.lineTo(px + a.x2, py + a.y2);
        if (a.split) {
          path.moveTo(px + a.x3, py + a.y3);
          path.lineTo(px + a.x4, py + a.y4);
        }
      } else {
        path.addArc(
            Rect.fromCircle(center: Offset(px + a.cx, py + a.cy), radius: mid),
            a.sa,
            a.ea - a.sa);
      }

      // Cada traço (idx) é a conexão de uma cadeia específica — os dois
      // traços de uma célula (D ou A/B) são independentes entre si, então
      // uma cadeia acender o seu nunca deve alterar a aparência do outro:
      // sem match aqui, sempre o estilo neutro normal, igual a uma célula
      // totalmente intocada.
      if (matches.isEmpty) {
        canvas.drawPath(path, _kNeutralArc);
      } else {
        final color = matches.first.color;
        // brilho (equivalente ao shadowBlur do canvas)
        canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = s * 0.16
              ..strokeCap = StrokeCap.round
              ..color = color
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.15));
        canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = s * 0.16
              ..strokeCap = StrokeCap.round
              ..color = color);
      }
    }
  }

  void _drawDirArrow(
      Canvas canvas, double px, double py, int dirEdge, Color color) {
    final cx = px + kCell / 2, cy = py + kCell / 2;
    final angle = (dirEdge - 1) * math.pi / 2;
    const s = kCell * 0.3;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angle);
    final tri = Path()
      ..moveTo(s, 0)
      ..lineTo(-s * 0.5, -s * 0.75)
      ..lineTo(-s * 0.5, s * 0.75)
      ..close();
    canvas.drawPath(
        tri,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, kCell * 0.075));
    canvas.drawPath(tri, Paint()..color = color);
    canvas.restore();
  }

  /// Asterisco de 8 pontas (o '✳' do protótipo), desenhado à mão para
  /// não depender da fonte de emojis. Quando [lit] (cadeia completa), ganha
  /// um brilho por trás e fica maior/mais grosso — o indicativo de "conectado".
  void _drawEndMarker(Canvas canvas, double px, double py, Color color,
      {bool lit = false}) {
    final cx = px + kCell / 2, cy = py + kCell / 2;
    final radius = kCell * (lit ? 0.28 : 0.22);
    if (lit) {
      canvas.drawCircle(
          Offset(cx, cy),
          radius * 1.3,
          Paint()
            ..color = color.withValues(alpha: 0.55)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, kCell * 0.14));
    }
    final paint = Paint()
      ..color = lit ? Colors.white : color
      ..strokeWidth = kCell * (lit ? 0.1 : 0.08)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
          Offset(cx - math.cos(a) * radius, cy - math.sin(a) * radius),
          Offset(cx + math.cos(a) * radius, cy + math.sin(a) * radius),
          paint);
    }
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}

/// Confete por cima do tabuleiro, em camada própria (ver `GameScreen`) —
/// mesmas coordenadas de referência do [BoardPainter] (escala por
/// [kCell] × [cols]).
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final int cols;

  ParticlePainter({
    required this.particles,
    required this.cols,
    required Listenable repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    if (particles.isEmpty) return;
    canvas.save();
    canvas.scale(size.width / (cols * kCell));
    final paint = Paint();
    for (final p in particles) {
      paint.color =
          p.color.withValues(alpha: (p.life / p.maxLife).clamp(0.0, 1.0));
      canvas.drawCircle(Offset(p.x, p.y), p.size, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}
