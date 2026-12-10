import 'package:flutter_test/flutter_test.dart';

import 'package:arc_chain/core/engine.dart';
import 'package:arc_chain/ui/tutorial/tutorial_cards.dart';

/// Ver o teste "fases 1–300 continuam exatamente as mesmas".
const _kLevelsFingerprint = 1270277138;

void main() {
  test('todas as fases geram tabuleiro válido e determinístico', () {
    // Rampa original (1–100) inteira, mais uma amostra do modo infinito
    // (101 em diante) cobrindo cada patamar do ciclo de 8 grupos.
    final sampleIds = [
      for (var id = 1; id <= 100; id++) id,
      101, 106, 111, 116, 121, 126, 131, 136, // um ciclo completo (40 fases)
      141, 180, 500, // vários ciclos adiante, deve repetir certinho
    ];
    for (final id in sampleIds) {
      final level = levelForId(id);
      final a = GameBoard.generate(level);
      final b = GameBoard.generate(level);
      expect(a.rows, level.rows);
      expect(a.cols, level.cols);
      expect(a.chains.length, level.chains);
      expect(a.minTaps, greaterThanOrEqualTo(minTapsFloor(id, level.chains)));
      expect(a.maxTaps, lessThanOrEqualTo(kMaxAcceptableTaps));
      expect(a.maxTaps, greaterThan(a.minTaps));
      // mesma seed => mesmo tabuleiro
      expect(a.grid, b.grid);
      expect(a.chains.map((c) => c.startDir).toList(),
          b.chains.map((c) => c.startDir).toList());
    }

    // O ciclo do modo infinito se repete a cada 40 fases (8 grupos × 5).
    expect(levelForId(101).rows, levelForId(141).rows);
    expect(levelForId(101).cols, levelForId(141).cols);
    expect(levelForId(106).rows, levelForId(146).rows);
  });

  test('cache de geração devolve cópias independentes', () {
    final level = levelForId(37);
    final a = GameBoard.generate(level);
    final b = GameBoard.generate(level); // vem do cache
    final original = a.grid[0][0];
    a.grid[0][0] = original == 'A' ? 'B' : 'A';
    a.chains.first.startDir = (a.chains.first.startDir + 1) % 4;
    a.chains.first.success = true;
    expect(b.grid[0][0], original);
    expect(b.chains.first.success, isFalse);
    final c = GameBoard.generate(level);
    expect(c.grid, b.grid);
    expect(c.chains.map((ch) => ch.startDir).toList(),
        b.chains.map((ch) => ch.startDir).toList());
  });

  test('fases 1–300 continuam exatamente as mesmas', () {
    // Impressão digital (FNV-1a) de cada tabuleiro gerado. Se este teste
    // falhar depois de uma otimização, a otimização mudou fases que os
    // jogadores já conhecem. Só atualize o valor se a mudança nas fases
    // for intencional.
    var hash = 0x811c9dc5;
    void feed(String s) {
      for (final u in s.codeUnits) {
        hash = ((hash ^ u) * 0x01000193) & 0xFFFFFFFF;
      }
    }

    for (var id = 1; id <= 300; id++) {
      final b = GameBoard.generate(levelForId(id));
      feed('$id ${b.rows}x${b.cols} ${b.minTaps} ${b.maxTaps} ');
      for (final row in b.grid) {
        feed(row.join());
      }
      for (final ch in b.chains) {
        feed(' ${ch.start.key}>${ch.end.key} ${ch.startDir} '
            '${ch.path.map((p) => p.key).join(';')}');
      }
    }
    expect(hash, _kLevelsFingerprint);
  });

  test('seguir as dicas leva cada cadeia ao próprio fim', () {
    for (final id in [1, 7, 23, 60, 120]) {
      final board = GameBoard.generate(levelForId(id));
      for (var i = 0; i < board.chains.length; i++) {
        var steps = 0;
        while (true) {
          final tap = board.hintTapForChain(i);
          if (tap == null) break;
          final ch = board.chains[i];
          if (tap == ch.start) {
            ch.startDir = (ch.startDir + 1) % 4;
          } else {
            final t = board.grid[tap.r][tap.c];
            expect(t == 'A' || t == 'B', isTrue,
                reason: 'dica só toca células giráveis');
            board.grid[tap.r][tap.c] = t == 'A' ? 'B' : 'A';
          }
          steps++;
          expect(steps, lessThan(60), reason: 'fase $id, cadeia $i');
        }
      }
    }
  });

  test('cenas do tutorial: falham antes do toque e conectam depois', () {
    for (final def in kTutorialCards) {
      final scene = TutorialScene(def);
      final before = resolveChains(scene.before);
      final after = resolveChains(scene.after);
      if (def.tap == null) {
        expect(before.every((r) => r.success), isTrue, reason: def.id);
      } else {
        expect(before.every((r) => r.success), isFalse, reason: def.id);
        expect(after.every((r) => r.success), isTrue, reason: def.id);
      }
      // O fim da cena mostra tudo aceso e conectado.
      final (board, _) = scene.stateAt(scene.duration - 0.01);
      expect(board.chains.every((c) => c.success), isTrue, reason: def.id);
    }
  });

  test('exits dos arcos batem com a tabela de pares', () {
    expect(getExit('A', 3), 0);
    expect(getExit('A', 0), 3);
    expect(getExit('A', 2), 1);
    expect(getExit('B', 0), 1);
    expect(getExit('B', 3), 2);
    expect(getExit('D', 3), 1);
    expect(getExit('D', 0), 2);
  });
}
