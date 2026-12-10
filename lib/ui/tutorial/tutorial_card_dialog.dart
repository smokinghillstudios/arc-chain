import 'dart:io';

import 'package:flutter/material.dart';

import '../../controller/progress.dart';
import '../../l10n/l10n.dart';
import '../theme.dart';
import 'tutorial_cards.dart';

/// Cards automáticos do tutorial desligados sob `flutter test` (mesmo
/// padrão de `Sfx`/`AdsService`): um diálogo por cima do jogo travaria os
/// testes de fluxo.
final bool kTutorialEnabled =
    !Platform.environment.containsKey('FLUTTER_TEST');

/// Cartão claro arredondado (porte do pager do ARCO) com a animação, título
/// e frase, os pontinhos de progresso e a seta pra frente. Toque na
/// animação também avança; o último toque fecha.
class _TutorialCardPager extends StatefulWidget {
  final List<TutorialCardDef> cards;
  final bool help;
  const _TutorialCardPager({required this.cards, this.help = false});

  @override
  State<_TutorialCardPager> createState() => _TutorialCardPagerState();
}

class _TutorialCardPagerState extends State<_TutorialCardPager> {
  final _page = PageController();
  int _index = 0;

  bool get _last => _index >= widget.cards.length - 1;

  void _next() {
    if (_last) {
      Navigator.of(context).pop();
    } else {
      _page.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 56).clamp(240.0, 340.0);
    final text = tutorialCardText(context.l10n, widget.cards[_index].id);
    return Center(
      child: Material(
        color: paper,
        borderRadius: BorderRadius.circular(26),
        elevation: 12,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.help)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        const SizedBox(width: 26),
                        Expanded(
                          child: Text(
                            context.l10n.helpTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                              color: ink,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          tooltip: context.l10n.close,
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.close_rounded,
                            size: 26,
                            color: ink.withValues(alpha: .6),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  // Os cenários são 4×3 (largura × altura).
                  height: (width - 8) * 3 / 4,
                  child: PageView.builder(
                    controller: _page,
                    itemCount: widget.cards.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (_, i) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _next,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: TutorialCardView(
                          key: ValueKey(widget.cards[i].id),
                          def: widget.cards[i],
                        ),
                      ),
                    ),
                  ),
                ),
                if (text != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
                    child: Column(
                      children: [
                        Text(
                          text.$1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          text.$2,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF5B5549),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.cards.length > 1) ...[
                      for (var i = 0; i < widget.cards.length; i++)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _index ? ink : paperLine,
                          ),
                        ),
                      const SizedBox(width: 18),
                    ],
                    Material(
                      color: ink,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: _next,
                        customBorder: const CircleBorder(),
                        child: const SizedBox(
                          width: 46,
                          height: 46,
                          child: Icon(
                            Icons.arrow_forward_rounded,
                            size: 24,
                            color: paper,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  context.l10n.next,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF5C6871),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showPager(
  BuildContext context,
  List<TutorialCardDef> cards, {
  bool help = false,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: help,
    barrierLabel: 'tutorial',
    barrierColor: Colors.black.withValues(alpha: .62),
    transitionDuration: const Duration(milliseconds: 200),
    transitionBuilder: (_, anim, _, child) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween(begin: .94, end: 1.0).animate(
          CurvedAnimation(parent: anim, curve: Curves.easeOut),
        ),
        child: child,
      ),
    ),
    pageBuilder: (_, _, _) => _TutorialCardPager(cards: cards, help: help),
  );
}

/// Ao abrir uma fase: mostra sozinho o 1º card de
/// [tutorialCardsForLevel] ainda não visto, UMA vez (grava como visto ANTES
/// de abrir). Não faz nada sob `flutter test`.
Future<void> maybeShowTutorialForLevel(
    BuildContext context, int levelId, int chains) async {
  if (!kTutorialEnabled) return;
  final seen = await Progress.instance.loadSeenTutorialCards();
  final id = tutorialCardsForLevel(levelId, chains)
      .where((c) => !seen.contains(c))
      .firstOrNull;
  if (id == null) return;
  final def = tutorialCardById(id);
  if (def == null || !context.mounted) return;
  await Progress.instance.saveSeenTutorialCards({...seen, id});
  if (!context.mounted) return;
  await _showPager(context, [def]);
}

/// Ajuda (?): galeria com TODOS os cards, na ordem de [kTutorialCards].
Future<void> showTutorialHelp(BuildContext context) =>
    _showPager(context, kTutorialCards, help: true);

/// Título e frase de cada card (null para um id sem texto).
(String, String)? tutorialCardText(AppLocalizations l, String id) =>
    switch (id) {
      'basics' => (l.cardBasicsTitle, l.cardBasicsText),
      'start' => (l.cardStartTitle, l.cardStartText),
      'wrap' => (l.cardWrapTitle, l.cardWrapText),
      'meet' => (l.cardMeetTitle, l.cardMeetText),
      _ => null,
    };
