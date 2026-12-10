import 'package:flutter/material.dart';

import '../../core/trophies.dart';
import '../theme.dart';
import '../widgets/trophy_icons.dart';

/// Popup de celebração ao desbloquear 1+ troféus — o símbolo dourado da
/// categoria de cada um ([trophyCategoryGlyph]) num círculo dourado, com o
/// marco conquistado embaixo (`30/30`, mesmo estilo do azulejo da sala de
/// troféus), sem palavras (mesmo estilo do diálogo de vitória). Se [ids] tiver mais de um troféu, mostra
/// em fila: toque avança pro próximo, último toque fecha.
Future<void> showTrophyUnlockedDialog(
  BuildContext context, {
  required List<String> ids,
}) {
  if (ids.isEmpty) return Future<void>.value();
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: const Color(0xFF4A7FA5).withValues(alpha: 0.88),
    builder: (_) => _TrophyUnlockedDialog(ids: ids),
  );
}

class _TrophyUnlockedDialog extends StatefulWidget {
  final List<String> ids;
  const _TrophyUnlockedDialog({required this.ids});

  @override
  State<_TrophyUnlockedDialog> createState() => _TrophyUnlockedDialogState();
}

class _TrophyUnlockedDialogState extends State<_TrophyUnlockedDialog> {
  int _index = 0;

  void _advance() {
    if (_index >= widget.ids.length - 1) {
      Navigator.of(context).pop();
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final def = kTrophies.firstWhere((t) => t.id == widget.ids[_index]);
    return GestureDetector(
      onTap: _advance,
      child: Dialog(
        backgroundColor: const Color(0xFFFAFAF8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 40, 40, 36),
          child: _TrophyBurst(
            key: ValueKey(_index),
            category: def.category,
            threshold: def.threshold,
          ),
        ),
      ),
    );
  }
}

/// Símbolo dourado da categoria do troféu, com um "pop" de entrada (escala
/// com overshoot) — toca uma vez por troféu mostrado.
class _TrophyBurst extends StatefulWidget {
  final TrophyCategory category;
  final int threshold;
  const _TrophyBurst({
    super.key,
    required this.category,
    required this.threshold,
  });

  @override
  State<_TrophyBurst> createState() => _TrophyBurstState();
}

class _TrophyBurstState extends State<_TrophyBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.elasticOut.transform(_c.value);
        return Transform.scale(
          scale: t,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 116,
                height: 116,
                decoration: BoxDecoration(
                  color: accentGold.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: accentGold, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: accentGold.withValues(
                          alpha: 0.45 * t.clamp(0.0, 1.0)),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: trophyCategoryGlyph(
                  widget.category,
                  size: 64,
                  color: accentGold,
                ),
              ),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(
                  text: '${widget.threshold}',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: ink,
                  ),
                  children: [
                    TextSpan(
                      text: '/${widget.threshold}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        // >=4.5:1 sobre o fundo do diálogo (WCAG AA).
                        color: Color(0xFF696969),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
