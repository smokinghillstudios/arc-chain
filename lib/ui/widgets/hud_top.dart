import 'package:flutter/material.dart';

import '../../core/engine.dart';
import 'color_glyph.dart';
import '../../l10n/l10n.dart';

/// HUD superior estilo ARCO: toques | fase | engrenagem, em cards creme
/// arredondados. Proporções do original: 68 | flex | 62 numa largura de 352.
class HudTop extends StatelessWidget {
  final double width;
  final int remaining;
  final LevelDef level;
  final VoidCallback onSettings;

  /// Símbolos de cor nas bolinhas (acessibilidade).
  final bool showGlyphs;

  const HudTop({
    super.key,
    required this.width,
    required this.remaining,
    required this.level,
    required this.onSettings,
    this.showGlyphs = false,
  });

  @override
  Widget build(BuildContext context) {
    final scale = width / 352;
    final low = remaining <= 2;
    return SizedBox(
      width: width,
      child: Row(
        children: [
          SizedBox(
            width: 68 * scale,
            child: Semantics(
              label: context.l10n.movesLeftA11y(remaining),
              child: _HudCard(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _HudTitle(context.l10n.moves),
                        const SizedBox(height: 3),
                        _TapsCount(remaining: remaining, low: low),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _HudCard(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _HudTitle(context.l10n.objective),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < level.chains; i++)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4 * scale,
                            ),
                            // Tamanho fixo por escala do HUD — não encolhe com
                            // menos cores, só o grupo fica mais estreito.
                            child: ChainColorDot(
                              color: chainColors[i],
                              index: i,
                              size: 22 * scale,
                              showGlyph: showGlyphs,
                              shadow: [
                                BoxShadow(
                                  color: chainColors[i].withValues(alpha: 0.35),
                                  blurRadius: 4 * scale,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 62 * scale,
            child: _HudCard(
              child: IconButton(
                onPressed: onSettings,
                icon: const Icon(
                  Icons.settings_outlined,
                  color: Color(0xFF7C8C95),
                  size: 28,
                ),
                tooltip: context.l10n.settings,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Número de toques restantes — dá um "tique" (escala + flash dourado)
/// toda vez que [remaining] SOBE, usado quando os toques do vídeo premiado
/// são concedidos um de cada vez (ver `GameScreen._grantExtraTapsAnimated`).
class _TapsCount extends StatefulWidget {
  final int remaining;
  final bool low;
  const _TapsCount({required this.remaining, required this.low});

  @override
  State<_TapsCount> createState() => _TapsCountState();
}

class _TapsCountState extends State<_TapsCount>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  static const _gold = Color(0xFFF1C40F);

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scale = TweenSequence([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.28,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.28,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 60,
      ),
    ]).animate(_ctrl);
  }

  @override
  void didUpdateWidget(covariant _TapsCount old) {
    super.didUpdateWidget(old);
    if (widget.remaining > old.remaining) {
      _ctrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.low ? const Color(0xFFFF8C42) : const Color(0xFF536F84);
    final colorTween = TweenSequence([
      TweenSequenceItem(
        tween: ColorTween(begin: base, end: _gold),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: ColorTween(begin: _gold, end: base),
        weight: 60,
      ),
    ]);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Transform.scale(
        scale: _scale.value,
        child: Text(
          '${widget.remaining}',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w900,
            height: 1,
            color: colorTween.evaluate(_ctrl),
          ),
        ),
      ),
    );
  }
}

/// Título pequeno dos cards do HUD (JOGADAS / OBJETIVO) — estilo do ARCO.
class _HudTitle extends StatelessWidget {
  final String text;
  const _HudTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
        color: Color(0xFF8E9BA3),
      ),
    );
  }
}

class _HudCard extends StatelessWidget {
  final Widget child;
  const _HudCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F0E8),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: child,
    );
  }
}
