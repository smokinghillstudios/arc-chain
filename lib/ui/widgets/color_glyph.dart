import 'package:flutter/material.dart';

/// Símbolo geométrico da cor de índice [index] (0 círculo, 1 triângulo,
/// 2 quadrado, 3 losango, 4 cruz) centrado em [center], raio [r] — mesma
/// forma sob qualquer visão de cor. Cinza-escuro com contorno branco pra
/// ficar legível em cima de qualquer uma das 5 cores (porte do ARCO).
void paintColorGlyph(Canvas canvas, Offset center, double r, int index) {
  final cx = center.dx, cy = center.dy;
  final path = Path();
  switch (index % 5) {
    case 0:
      path.addOval(Rect.fromCircle(center: center, radius: r));
    case 1:
      final h = r * 1.15;
      path
        ..moveTo(cx, cy - h)
        ..lineTo(cx + h, cy + h * 0.85)
        ..lineTo(cx - h, cy + h * 0.85)
        ..close();
    case 2:
      path.addRect(Rect.fromCenter(center: center, width: r * 2, height: r * 2));
    case 3:
      final d = r * 1.25;
      path
        ..moveTo(cx, cy - d)
        ..lineTo(cx + d, cy)
        ..lineTo(cx, cy + d)
        ..lineTo(cx - d, cy)
        ..close();
    default:
      final l = r * 1.3, t = r * 0.55;
      path
        ..moveTo(cx - t, cy - l)
        ..lineTo(cx + t, cy - l)
        ..lineTo(cx + t, cy - t)
        ..lineTo(cx + l, cy - t)
        ..lineTo(cx + l, cy + t)
        ..lineTo(cx + t, cy + t)
        ..lineTo(cx + t, cy + l)
        ..lineTo(cx - t, cy + l)
        ..lineTo(cx - t, cy + t)
        ..lineTo(cx - l, cy + t)
        ..lineTo(cx - l, cy - t)
        ..lineTo(cx - t, cy - t)
        ..close();
  }
  canvas.drawPath(path, Paint()..color = const Color(0xFF4A4A4A));
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.28
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white.withValues(alpha: 0.75),
  );
}

/// Bolinha de cor de cadeia (HUD, detalhe da fase) com o símbolo da cor
/// por cima quando [showGlyph].
class ChainColorDot extends StatelessWidget {
  final Color color;
  final int index;
  final double size;
  final bool showGlyph;
  final List<BoxShadow>? shadow;

  const ChainColorDot({
    super.key,
    required this.color,
    required this.index,
    required this.size,
    required this.showGlyph,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: shadow,
      ),
      child: showGlyph
          ? CustomPaint(painter: _DotGlyphPainter(index))
          : null,
    );
  }
}

class _DotGlyphPainter extends CustomPainter {
  final int index;
  const _DotGlyphPainter(this.index);

  @override
  void paint(Canvas canvas, Size size) => paintColorGlyph(
      canvas, size.center(Offset.zero), size.width * 0.24, index);

  @override
  bool shouldRepaint(_DotGlyphPainter old) => old.index != index;
}

/// Ícone do botão de símbolos de cor (porte do `ColorGlyphIcon` do ARCO):
/// a peça de arco do jogo (duas pontas de círculo opostas) ganhando um
/// triângulo no centro quando [enabled].
class ColorGlyphIcon extends StatelessWidget {
  final bool enabled;
  final Color color;
  final double size;

  const ColorGlyphIcon({
    super.key,
    required this.enabled,
    required this.color,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ColorGlyphIconPainter(enabled: enabled, color: color),
    );
  }
}

class _ColorGlyphIconPainter extends CustomPainter {
  final bool enabled;
  final Color color;

  const _ColorGlyphIconPainter({required this.enabled, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 44;
    final cx = 22 * s, cy = 22 * s;
    const arcR = 19.5;
    final r = Radius.circular(arcR * s);
    final arcs = Path()
      ..moveTo(cx, (22 - arcR) * s)
      ..arcToPoint(Offset((22 - arcR) * s, cy), radius: r)
      ..moveTo(cx, (22 + arcR) * s)
      ..arcToPoint(Offset((22 + arcR) * s, cy), radius: r);
    canvas.drawPath(
      arcs,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5 * s
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    if (!enabled) return;
    final h = 10 * s;
    canvas.drawPath(
      Path()
        ..moveTo(cx, cy - h)
        ..lineTo(cx + h * 0.93, cy + h * 0.72)
        ..lineTo(cx - h * 0.93, cy + h * 0.72)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_ColorGlyphIconPainter old) =>
      old.enabled != enabled || old.color != color;
}
