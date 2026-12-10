import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Fundo do mapa de fases: degradê em tons pastel que percorre um ciclo de
/// 5 cores a cada 20 fases (um tom a cada 4), com a trama de arcos A/B do
/// tabuleiro por cima em branco translúcido.
///
/// Pinta só a faixa visível [top]–[bottom] do mapa. Tudo é função da
/// posição no mapa (ancorada na base, onde fica a fase 1): o desenho não
/// muda ao rolar nem quando a trilha cresce.
void paintMapBackground(Canvas canvas, Size size, double top, double bottom) {
  top = math.max(0, top);
  bottom = math.min(size.height, bottom);
  final window = Rect.fromLTRB(0, top, size.width, bottom);

  _paintLoopGround(canvas, size, window);
  // Luz lateral suave (mais claro à esquerda, mais escuro à direita).
  canvas.drawRect(
    window,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(size.width, 0),
        [
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0),
          Colors.black.withValues(alpha: 0.08),
        ],
        const [0, 0.45, 1],
      ),
  );
  _paintTrama(canvas, size, top, bottom);
}

/// Tons do ciclo (azul, verde-água, areia, rosado, lavanda) — claros o
/// bastante pra serem suaves, escuros o bastante pros nós brancos e a
/// trama aparecerem.
const List<Color> _loop = [
  Color(0xFF86A9C4),
  Color(0xFF86B4AE),
  Color(0xFFC9AE84),
  Color(0xFFC9969F),
  Color(0xFFA496C6),
];

/// Cor do ciclo na altura [y] do mapa: a fase "contínua" ali (inverso de
/// `levelSlot` — 5 fases a cada 6 slots de 78px, a partir de 110px da
/// base), um tom a cada 4 fases, de volta ao primeiro a cada 20.
Color _loopColorAt(Size size, double y) {
  final slot = (size.height - 110 - y) / 78.0;
  final t = math.max(0.0, slot * 5 / 6) / 4;
  final i = t.floor();
  return Color.lerp(_loop[i % _loop.length], _loop[(i + 1) % _loop.length],
      t - i)!;
}

void _paintLoopGround(Canvas canvas, Size size, Rect window) {
  const samples = 32;
  final colors = <Color>[];
  final stops = <double>[];
  for (var k = 0; k <= samples; k++) {
    final f = k / samples;
    colors.add(_loopColorAt(size, window.top + window.height * f));
    stops.add(f);
  }
  canvas.drawRect(
    window,
    Paint()
      ..shader = ui.Gradient.linear(
          window.topCenter, window.bottomCenter, colors, stops),
  );
}

/// Tamanho da célula da trama — o mesmo `kCell` do tabuleiro.
const double _c = 46;
const double _r = _c / 2;

/// Pseudoaleatório estável por célula: depende só da célula, não da ordem
/// de desenho.
double _hash01(int a, int b) {
  var h = (a * 374761393 + b * 668265263 + 1442695041) & 0xFFFFFFFF;
  h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF;
  h = h ^ (h >> 16);
  return (h & 0xFFFFFF) / 0x1000000;
}

/// Trama de arcos: cada célula de uma grade ancorada na base do mapa
/// (linha 0 embaixo) recebe os dois quartos de círculo de uma peça A ou B.
void _paintTrama(Canvas canvas, Size size, double top, double bottom) {
  final cols = (size.width / _c).ceil() + 1;
  final ox = (size.width - cols * _c) / 2;
  final row0 = math.max(0, ((size.height - bottom) / _c).floor() - 1);
  final row1 = ((size.height - top) / _c).ceil() + 1;
  final p = Path();
  for (var row = row0; row <= row1; row++) {
    final y = size.height - (row + 1) * _c;
    for (var col = 0; col < cols; col++) {
      final x = ox + col * _c;
      if (_hash01(row, col) < 0.5) {
        p
          ..addArc(Rect.fromCircle(center: Offset(x, y), radius: _r), 0,
              math.pi / 2)
          ..addArc(Rect.fromCircle(center: Offset(x + _c, y + _c), radius: _r),
              math.pi, math.pi / 2);
      } else {
        p
          ..addArc(Rect.fromCircle(center: Offset(x + _c, y), radius: _r),
              math.pi / 2, math.pi / 2)
          ..addArc(Rect.fromCircle(center: Offset(x, y + _c), radius: _r),
              -math.pi / 2, math.pi / 2);
      }
    }
  }
  canvas.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.14),
  );
}
