import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Dica por inatividade (porte da `HintHandOverlay` do ARCO): uma mãozinha
/// aparece sobre a célula sugerida, "toca" (aperta e solta), some e repete
/// — ciclo de 1,8s enquanto a dica estiver ativa. No Arc Chain o gesto é um
/// toque único (girar uma peça ou a seta de início), não um arrasto.
class HintHand extends StatefulWidget {
  /// Centro da célula sugerida, em coordenadas do tabuleiro.
  final Offset center;
  final double cellPx;

  const HintHand({super.key, required this.center, required this.cellPx});

  @override
  State<HintHand> createState() => _HintHandState();
}

class _HintHandState extends State<HintHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fontSize = widget.cellPx * 0.62;
    return Positioned(
      // A ponta do dedo do emoji fica ~ (32%, 8%) da caixa: alinha ela com
      // o centro da célula.
      left: widget.center.dx - fontSize * 0.32,
      top: widget.center.dy - fontSize * 0.08,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final (scale, opacity) = _handState(_c.value);
            return Opacity(
              opacity: opacity,
              child: Transform.scale(
                scale: scale,
                alignment: const Alignment(-0.35, -0.85),
                child: child,
              ),
            );
          },
          child: Text('👆', style: TextStyle(fontSize: fontSize, height: 1)),
        ),
      ),
    );
  }
}

// Fases do ciclo (0..1): aparece → aperta → segura → solta → some → pausa.
(double, double) _handState(double t) {
  const fadeIn = 0.12, press = 0.26, hold = 0.42, release = 0.56, fade = 0.68;
  if (t < fadeIn) return (1.0, t / fadeIn);
  if (t < press) {
    return (lerpDouble(1.0, 0.82, (t - fadeIn) / (press - fadeIn))!, 1.0);
  }
  if (t < hold) return (0.82, 1.0);
  if (t < release) {
    return (lerpDouble(0.82, 1.0, (t - hold) / (release - hold))!, 1.0);
  }
  if (t < fade) return (1.0, 1 - (t - release) / (fade - release));
  return (1.0, 0.0);
}
