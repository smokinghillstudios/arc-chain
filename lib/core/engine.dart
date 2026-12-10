import 'dart:collection';
import 'dart:ui' show Color;

/// PRNG mulberry32 — porte fiel do protótipo JS, para que cada fase
/// gere sempre o mesmo tabuleiro a partir da mesma seed.
class Mulberry32 {
  int _s;
  Mulberry32(int seed) : _s = seed & 0xFFFFFFFF;

  static int _imul(int a, int b) => (a * b) & 0xFFFFFFFF;

  double nextDouble() {
    _s = (_s + 0x6D2B79F5) & 0xFFFFFFFF;
    int t = _s;
    t = _imul(t ^ (t >> 15), t | 1);
    t = (((t + _imul(t ^ (t >> 7), t | 61)) & 0xFFFFFFFF) ^ t) & 0xFFFFFFFF;
    t = t ^ (t >> 14);
    return t / 4294967296;
  }
}

// Bordas: 0=TOP, 1=RIGHT, 2=BOTTOM, 3=LEFT
const Map<String, List<List<int>>> arcPairs = {
  'A': [
    [3, 0],
    [2, 1]
  ],
  'B': [
    [0, 1],
    [3, 2]
  ],
  'D': [
    [3, 1],
    [0, 2]
  ],
};

int? getExit(String arcType, int entryEdge) {
  // Chamado em laços quentes (geração e resolução de cadeias) — percorre
  // os pares direto, sem alocar listas intermediárias.
  for (final p in arcPairs[arcType]!) {
    if (p[0] != entryEdge && p[1] != entryEdge) continue;
    final exit = p[0] == entryEdge ? p[1] : p[0];
    if (exit != entryEdge) return exit;
  }
  return null;
}

int pairIndex(String arcType, int entry, int exit) {
  final pairs = arcPairs[arcType]!;
  for (var i = 0; i < pairs.length; i++) {
    final a = pairs[i][0], b = pairs[i][1];
    if ((a == entry && b == exit) || (a == exit && b == entry)) return i;
  }
  return -1;
}

int opposite(int edge) => (edge + 2) % 4;

const Map<int, List<int>> exitToDelta = {
  0: [-1, 0],
  1: [0, 1],
  2: [1, 0],
  3: [0, -1],
};

const List<Color> chainColors = [
  Color(0xFFF1C40F),
  Color(0xFF78B9F2),
  Color(0xFF81C995),
  Color(0xFFF28B82),
  Color(0xFFC6A7F5),
];

/// Definição de uma fase: tabuleiro retangular (mais alto que largo nas
/// fases avançadas, para aproveitar a tela vertical do celular).
class LevelDef {
  final int id;
  final int rows;
  final int cols;
  final int chains;
  final int seed;
  const LevelDef(this.id, this.rows, this.cols, this.chains, this.seed);
}

/// A cada [_kCheckpointEvery] fases (mesmo agrupamento das paradas de vídeo
/// do mapa) a dificuldade dá um respiro: um passo pra trás antes de
/// continuar subindo — a "onda" que sobe e desce em vez de só crescer.
/// Só vale para a rampa inicial (fases 1–100); depois disso o modo
/// infinito (ver [_endlessChains] etc.) já tem sua própria onda.
const int _kCheckpointEvery = 5;
const Set<int> _reliefGroups = {4, 9, 14};

/// Última fase da rampa inicial — a partir daqui entra o modo infinito
/// (ciclo, ver [_endlessChains]/[_endlessRows]/[_endlessCols]).
const int _kRampEnd = 100;

/// Teto de tabuleiro: 7 colunas × 10 linhas — acima disso fica ruim de
/// jogar (células pequenas demais / difícil de tocar com precisão).
const int _maxCols = 7;
const int _maxRows = 10;

/// Teto de toques máximos aceitável numa fase — `GameBoard.generate`
/// tenta várias vezes até achar um tabuleiro dentro desse limite.
const int kMaxAcceptableTaps = 50;

/// Piso de `maxTaps` (o teto de toques da fase, que também é o "toques
/// para 1★") — fases muito curtas (poucas cadeias, tabuleiro pequeno)
/// podiam ter só 4-5 toques de folga antes de perder, o que passa rápido
/// demais mesmo pra 1 estrela. Nenhuma fase fica abaixo disso.
const int kMinMaxTaps = 10;

/// Modo infinito (fases além de [_kRampEnd]): em vez de continuar travado
/// no teto pra sempre, cadeias e altura do tabuleiro oscilam juntas num
/// ciclo de 8 grupos de 5 fases (40 fases por volta completa) — índice =
/// fase do ciclo (`eg % 8`). A fase 0 do ciclo bate com o teto da rampa
/// (7×10, 5 cadeias), então a virada 100→101 é suave, sem degrau. A
/// largura já fica no teto (7) o tempo todo — só a altura oscila.
const List<int> _endlessChains = [5, 4, 4, 3, 3, 4, 4, 5];
const List<int> _endlessRows = [10, 9, 9, 8, 8, 9, 9, 10];
const List<int> _endlessCols = [7, 7, 7, 7, 7, 7, 7, 7];

/// Definição de uma fase, calculada sob demanda a partir do `id` — sem
/// lista nem teto: fases 1–100 seguem a rampa original de sempre; a partir
/// da 101 entra o ciclo do modo infinito (ver [_endlessChains] etc.). Como
/// é puramente uma função de `id` (a seed é `10000 + id`), o mesmo `id`
/// sempre gera exatamente o mesmo tabuleiro em qualquer aparelho.
LevelDef levelForId(int id) {
  final g = (id - 1) ~/ _kCheckpointEvery;
  final p = (id - 1) % _kCheckpointEvery;
  const extraByPosition = [0, 0, 1, 0, 1];

  int rows, cols, chainsBase;
  if (id <= _kRampEnd) {
    final relief = _reliefGroups.contains(g);
    final rowTier = (g ~/ 3).clamp(0, _maxRows - 6);
    rows = 6 + rowTier - (relief ? 1 : 0);
    final colTier = (g ~/ 6).clamp(0, _maxCols - 6);
    cols = 6 + colTier;
    final chainsTier = (g ~/ 4).clamp(0, 4);
    chainsBase = 1 + chainsTier - (relief ? 1 : 0);
  } else {
    final eg = (id - _kRampEnd - 1) ~/ _kCheckpointEvery;
    final cyclePhase = eg % _endlessChains.length;
    rows = _endlessRows[cyclePhase];
    cols = _endlessCols[cyclePhase];
    chainsBase = _endlessChains[cyclePhase];
  }

  final chains = (chainsBase + extraByPosition[p]).clamp(1, 5);
  return LevelDef(id, rows, cols, chains, 10000 + id);
}

/// Piso mínimo de `minTaps` (já sobre o custo real, ver
/// `GameBoard._realMinTapsForChain`) por faixa de fase — garante que a
/// fase nunca fique fácil demais mesmo quando a seed sorteia um caminho
/// curto. Fases com poucas cadeias num tabuleiro pequeno têm um teto real
/// mais baixo (o tabuleiro é toroidal — sempre existe um atalho curto
/// quando há pouca coisa disputando espaço) — pedir mais que isso faria
/// `GameBoard.generate` esgotar as 300 tentativas sempre à toa, então o
/// piso respeita esse teto por quantidade de cadeias.
int minTapsFloor(int id, int chains) {
  if (id <= 3) return 1;
  final base = id <= 20 ? 3 : 5;
  final chainCap = switch (chains) {
    1 => 2,
    2 => 4,
    _ => base,
  };
  return base < chainCap ? base : chainCap;
}

/// (posição de linha, lado) de onde cada cadeia começa, por quantidade de
/// cadeias — posição de linha: um "slot" de 0 (topo) a 4 (base), lado:
/// 0=esquerda, 1=direita. Duas cadeias em lados opostos (colunas opostas)
/// nunca dividem o mesmo slot — se dividissem, cairiam na mesma linha do
/// tabuleiro (ver `startRow` em `GameBoard.generate`), o que confunde
/// visualmente qual início pertence a qual cadeia.
const List<List<(int, int)>> _startLayouts = [
  [],
  [(2, 0)], // 1: esquerda centro
  [(1, 0), (3, 1)], // 2: esquerda meio-alto, direita meio-baixo
  [(0, 0), (2, 1), (4, 0)], // 3: esquerda topo, direita centro, esquerda base
  [(0, 0), (1, 1), (3, 0), (4, 1)], // 4: os 4 cantos, lado oposto sempre 1 slot adiante
  [(0, 0), (1, 1), (2, 0), (3, 0), (4, 1)], // 5: topo×2, esquerda-centro, base×2
];

class Pos {
  final int r, c;
  const Pos(this.r, this.c);
  String get key => '$r,$c';

  @override
  bool operator ==(Object other) => other is Pos && other.r == r && other.c == c;
  @override
  int get hashCode => r * 997 + c;
}

class Chain {
  final Pos start;
  final Pos end;
  final Color color;
  final List<Pos> path;
  bool success = false;
  int startDir;
  Chain(
      {required this.start,
      required this.end,
      required this.color,
      required this.path,
      required this.startDir});
}

/// Tabuleiro gerado para uma fase: grade de tipos de arco + cadeias.
class GameBoard {
  final int rows;
  final int cols;
  final List<List<String>> grid;
  final List<Chain> chains;
  final int minTaps;
  final int maxTaps;
  final List<List<String>> originalGrid;
  final List<int> originalStartDirs;

  GameBoard._(
      this.rows, this.cols, this.grid, this.chains, this.minTaps, this.maxTaps)
      : originalGrid = grid.map((r) => List<String>.from(r)).toList(),
        originalStartDirs = chains.map((c) => c.startDir).toList();

  /// Tabuleiro montado à mão (cenas do tutorial) — sem geração nem metas
  /// de toques.
  GameBoard.custom({
    required int rows,
    required int cols,
    required List<List<String>> grid,
    required List<Chain> chains,
  }) : this._(rows, cols, grid, chains, 0, 0);

  void reset() {
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        grid[r][c] = originalGrid[r][c];
      }
    }
    for (var i = 0; i < chains.length; i++) {
      chains[i].startDir = originalStartDirs[i];
      chains[i].success = false;
    }
  }

  static late Mulberry32 _rand;

  static String _randomBaseType() {
    final r = _rand.nextDouble();
    if (r < 0.10) return 'D';
    return _rand.nextDouble() < 0.5 ? 'A' : 'B';
  }

  static List<T> _shuffle<T>(List<T> arr) {
    for (var i = arr.length - 1; i > 0; i--) {
      final j = (_rand.nextDouble() * (i + 1)).floor();
      final tmp = arr[i];
      arr[i] = arr[j];
      arr[j] = tmp;
    }
    return arr;
  }

  /// Busca um caminho auto-evitante num grid toroidal (linhas e colunas
  /// podem ter tamanhos diferentes) do início ao fim, evitando células já
  /// usadas por outras cadeias (blocked).
  /// Deltas (linha, coluna) dos 4 movimentos, na ordem canônica que
  /// [_generatePath] embaralha a cada passo.
  static const List<int> _moveDr = [-1, 1, 0, 0];
  static const List<int> _moveDc = [0, 0, -1, 1];

  static List<Pos> _generatePath(
      Pos start, Pos end, int rows, int cols, Set<String> blocked) {
    // Visitados num vetor de bool indexado por célula (r * cols + c) em vez
    // de um Set de chaves String — a DFS chega a dezenas de milhares de
    // passos por fase. Mesma ordem de exploração e mesmo consumo do RNG de
    // antes, então os tabuleiros gerados são idênticos.
    final visited = List<bool>.filled(rows * cols, false);
    for (final key in blocked) {
      final sep = key.indexOf(',');
      visited[int.parse(key.substring(0, sep)) * cols +
          int.parse(key.substring(sep + 1))] = true;
    }
    final path = <Pos>[];
    var calls = 0;

    bool dfs(Pos cur) {
      calls++;
      if (calls > 20000) return false;
      path.add(cur);
      final curId = cur.r * cols + cur.c;
      visited[curId] = true;
      if (cur.r == end.r && cur.c == end.c) return true;

      final moves = _shuffle([0, 1, 2, 3]);
      for (final m in moves) {
        final nr = (cur.r + _moveDr[m] + rows) % rows;
        final nc = (cur.c + _moveDc[m] + cols) % cols;
        if (!visited[nr * cols + nc]) {
          if (dfs(Pos(nr, nc))) return true;
        }
      }
      path.removeLast();
      visited[curId] = false;
      return false;
    }

    dfs(start);
    return path;
  }

  static int _exitEdgeFrom(Pos a, Pos b, int rows, int cols) {
    final dr = ((b.r - a.r) + rows) % rows;
    final dc = ((b.c - a.c) + cols) % cols;
    if (dr == rows - 1) return 0;
    if (dr == 1) return 2;
    if (dc == 1) return 1;
    if (dc == cols - 1) return 3;
    return -1;
  }

  /// Custo real mínimo de toques pra levar [ch] do início até o próprio
  /// fim, dado o grid já gerado — 0-1 BFS sobre estados (célula, borda de
  /// entrada), mais 4 estados extras pro giro da seta de início (cada
  /// toque nela avança 1 borda — `startDir = (startDir + 1) % 4`, igual
  /// em `GameScreen._onCellTap` — então o custo pra alcançar uma direção é
  /// a distância cíclica). Existe pra detectar quando uma rota
  /// alternativa (não a intencional) resolve mais barato que o
  /// `chainMinTaps` calculado durante a geração — sem isso, a fase podia
  /// anunciar um número de toques maior do que o realmente necessário.
  static int _realMinTapsForChain(
      Chain ch, List<Chain> allChains, List<List<String>> grid, int rows, int cols) {
    final stateCount = 4 + rows * cols * 4;
    int gridId(int r, int c, int entry) => 4 + ((r * cols) + c) * 4 + entry;
    // Células de início/fim de qualquer cadeia (exceto o próprio fim, que é
    // checado antes) — calculado uma vez em vez de varrer as cadeias a cada
    // estado visitado.
    final markerCell = List<bool>.filled(rows * cols, false);
    for (final o in allChains) {
      markerCell[o.end.r * cols + o.end.c] = true;
      markerCell[o.start.r * cols + o.start.c] = true;
    }
    final dist = List<int>.filled(stateCount, 1 << 30);
    final done = List<bool>.filled(stateCount, false);
    final dq = Queue<int>();

    void relax(int id, int newDist, bool zeroCost) {
      if (!done[id] && newDist < dist[id]) {
        dist[id] = newDist;
        if (zeroCost) {
          dq.addFirst(id);
        } else {
          dq.addLast(id);
        }
      }
    }

    dist[ch.startDir] = 0;
    dq.addFirst(ch.startDir);

    var best = 1 << 30;
    while (dq.isNotEmpty) {
      final id = dq.removeFirst();
      if (done[id]) continue; // já processado com a distância final — pula
      done[id] = true;
      final d = dist[id];

      if (id < 4) {
        // Nó de direção da seta de início: girar (+1, custo 1) ou entrar
        // no tabuleiro nessa direção (custo 0).
        final dir = id;
        relax((dir + 1) % 4, d + 1, false);
        final d0 = exitToDelta[dir]!;
        final r0 = (ch.start.r + d0[0] + rows) % rows;
        final c0 = (ch.start.c + d0[1] + cols) % cols;
        relax(gridId(r0, c0, opposite(dir)), d, true);
        continue;
      }

      final rest = id - 4;
      final entry = rest % 4;
      final c = (rest ~/ 4) % cols;
      final r = rest ~/ (4 * cols);

      if (r == ch.end.r && c == ch.end.c) {
        if (d < best) best = d;
        continue;
      }
      if (markerCell[r * cols + c]) continue;

      final type = grid[r][c];
      if (type == 'D') {
        final exit = getExit('D', entry)!;
        final dl = exitToDelta[exit]!;
        final nr = (r + dl[0] + rows) % rows;
        final nc = (c + dl[1] + cols) % cols;
        relax(gridId(nr, nc, opposite(exit)), d, true);
      } else {
        for (final candidate in const ['A', 'B']) {
          final exit = getExit(candidate, entry)!;
          final matches = type == candidate;
          final dl = exitToDelta[exit]!;
          final nr = (r + dl[0] + rows) % rows;
          final nc = (c + dl[1] + cols) % cols;
          relax(gridId(nr, nc, opposite(exit)), matches ? d : d + 1, matches);
        }
      }
    }

    return best;
  }

  /// Dica: o próximo toque que leva a cadeia [chainIdx] ao próprio fim pelo
  /// caminho de menos toques, no estado ATUAL do tabuleiro — `start` da
  /// cadeia (girar a seta) ou uma célula A/B (trocar). `null` se a cadeia
  /// não tem caminho (ou já chega sem toque nenhum). Mesmo 0-1 BFS de
  /// [_realMinTapsForChain], guardando de onde veio cada estado pra
  /// reconstruir o 1º toque. Células em [frozenCells] (as de cadeias já
  /// conectadas) só podem ser atravessadas como estão — a dica nunca sugere
  /// desfazer o que já está certo.
  Pos? hintTapForChain(int chainIdx, {Set<String> frozenCells = const {}}) {
    final ch = chains[chainIdx];
    final stateCount = 4 + rows * cols * 4;
    int gridId(int r, int c, int entry) => 4 + ((r * cols) + c) * 4 + entry;
    final markerCell = List<bool>.filled(rows * cols, false);
    for (final o in chains) {
      markerCell[o.end.r * cols + o.end.c] = true;
      markerCell[o.start.r * cols + o.start.c] = true;
    }
    final dist = List<int>.filled(stateCount, 1 << 30);
    final done = List<bool>.filled(stateCount, false);
    final parent = List<int>.filled(stateCount, -1);
    // Toque feito na aresta que chegou a cada estado: -1 nenhum, -2 girar a
    // seta de início, >= 0 índice da célula trocada.
    final tapOnEdge = List<int>.filled(stateCount, -1);
    final dq = Queue<int>();

    void relax(int from, int id, int newDist, int tap) {
      if (!done[id] && newDist < dist[id]) {
        dist[id] = newDist;
        parent[id] = from;
        tapOnEdge[id] = tap;
        if (tap == -1) {
          dq.addFirst(id);
        } else {
          dq.addLast(id);
        }
      }
    }

    dist[ch.startDir] = 0;
    dq.add(ch.startDir);
    var bestEnd = -1;
    while (dq.isNotEmpty) {
      final id = dq.removeFirst();
      if (done[id]) continue;
      done[id] = true;
      final d = dist[id];
      if (id < 4) {
        relax(id, (id + 1) % 4, d + 1, -2);
        final d0 = exitToDelta[id]!;
        final r0 = (ch.start.r + d0[0] + rows) % rows;
        final c0 = (ch.start.c + d0[1] + cols) % cols;
        relax(id, gridId(r0, c0, opposite(id)), d, -1);
        continue;
      }
      final rest = id - 4;
      final entry = rest % 4;
      final c = (rest ~/ 4) % cols;
      final r = rest ~/ (4 * cols);
      if (r == ch.end.r && c == ch.end.c) {
        bestEnd = id;
        break; // 0-1 BFS: o 1º fim tirado da fila é o de menor custo
      }
      if (markerCell[r * cols + c]) continue;
      final type = grid[r][c];
      final frozen = frozenCells.contains('$r,$c');
      for (final candidate in type == 'D' ? const ['D'] : const ['A', 'B']) {
        final matches = type == candidate;
        if (!matches && frozen) continue;
        final exit = getExit(candidate, entry)!;
        final dl = exitToDelta[exit]!;
        final nr = (r + dl[0] + rows) % rows;
        final nc = (c + dl[1] + cols) % cols;
        relax(id, gridId(nr, nc, opposite(exit)), matches ? d : d + 1,
            matches ? -1 : r * cols + c);
      }
    }
    if (bestEnd < 0) return null;

    // Volta pelo caminho; o último toque encontrado (andando de trás pra
    // frente) é o 1º toque a partir do estado atual.
    var tap = -1;
    for (var id = bestEnd; id >= 0 && id != ch.startDir; id = parent[id]) {
      if (tapOnEdge[id] != -1) tap = tapOnEdge[id];
    }
    if (tap == -1) return null;
    if (tap == -2) return ch.start;
    return Pos(tap ~/ cols, tap % cols);
  }

  /// Cópia nova (estado inicial da fase) — grade e cadeias independentes,
  /// então mexer numa cópia nunca afeta outra.
  GameBoard _pristineCopy() => GameBoard._(
        rows,
        cols,
        [for (final r in originalGrid) List<String>.of(r)],
        [
          for (var i = 0; i < chains.length; i++)
            Chain(
                start: chains[i].start,
                end: chains[i].end,
                color: chains[i].color,
                path: chains[i].path,
                startDir: originalStartDirs[i]),
        ],
        minTaps,
        maxTaps,
      );

  /// Última fase gerada, no estado inicial. Abrir uma fase gera o mesmo
  /// tabuleiro duas vezes (detalhe da fase e tela de jogo, além de cada
  /// rebuild do diálogo); como a geração é determinística pela definição
  /// da fase, a repetição só copia em vez de gerar de novo.
  static (LevelDef, GameBoard)? _lastGenerated;

  static GameBoard generate(LevelDef level) {
    final cached = _lastGenerated;
    if (cached != null && _sameLevel(cached.$1, level)) {
      return cached.$2._pristineCopy();
    }
    final board = _generate(level);
    _lastGenerated = (level, board._pristineCopy());
    return board;
  }

  static bool _sameLevel(LevelDef a, LevelDef b) =>
      a.id == b.id &&
      a.rows == b.rows &&
      a.cols == b.cols &&
      a.chains == b.chains &&
      a.seed == b.seed;

  static GameBoard _generate(LevelDef level) {
    final rows = level.rows;
    final cols = level.cols;
    final numChains = level.chains;
    _rand = Mulberry32(level.seed); // mesma fase = sempre o mesmo tabuleiro

    int rowFor(int i) => ((i + 0.5) * rows / numChains).floor();
    final farColumn = cols ~/ 2;
    final startLayout = _startLayouts[numChains];
    final reservedStarts = <Pos>[];
    final reservedEnds = <Pos>[];
    for (var i = 0; i < numChains; i++) {
      final (slot, colSide) = startLayout[i];
      final startRow = (slot * (rows - 1) / 4).round();
      final startCol = colSide == 0 ? 0 : cols - 1;
      reservedStarts.add(Pos(startRow, startCol));
      reservedEnds.add(Pos(rowFor(numChains - 1 - i), farColumn));
    }

    var minTaps = 0;
    var genAttempt = 0;
    // Mais tentativas que antes: além de evitar vitória de graça, agora
    // também persegue o piso e o teto de toques abaixo.
    const maxGenAttempts = 300;
    final minTapsFloorForLevel = minTapsFloor(level.id, numChains);
    late List<List<String>> grid;
    late List<Chain> chains;

    List<List<String>>? bestGrid;
    List<Chain>? bestChains;
    var bestMinTaps = 0;
    var bestViolation = 1 << 30;

    while (true) {
      genAttempt++;

      // 1. preenchimento base aleatório
      grid = [
        for (var r = 0; r < rows; r++)
          [for (var c = 0; c < cols; c++) _randomBaseType()]
      ];

      // 2. gera o caminho de cada cadeia
      final globalBlocked = <String>{};
      chains = [];
      minTaps = 0;

      for (var i = 0; i < numChains; i++) {
        final start = reservedStarts[i];
        final end = reservedEnds[i];

        final blocked = Set<String>.from(globalBlocked);
        for (var j = 0; j < numChains; j++) {
          if (j == i) continue;
          blocked.add(reservedStarts[j].key);
          blocked.add(reservedEnds[j].key);
        }

        var path = _generatePath(start, end, rows, cols, blocked);
        var attempts = 0;
        while (path.isEmpty && attempts < 20) {
          path = _generatePath(start, end, rows, cols, blocked);
          attempts++;
        }
        if (path.isEmpty) {
          path = _generatePath(start, end, rows, cols, <String>{});
        }

        for (final p in path) {
          globalBlocked.add(p.key);
        }

        final requiredStartDir = path.length > 1
            ? _exitEdgeFrom(path[0], path[1], rows, cols)
            : 1;
        var initialStartDir = (_rand.nextDouble() * 4).floor();
        var chainMinTaps = (requiredStartDir - initialStartDir + 4) % 4;

        final turnCells = <({int r, int c, String required})>[];
        for (var k = 1; k < path.length - 1; k++) {
          final cell = path[k];
          final entry =
              opposite(_exitEdgeFrom(path[k - 1], cell, rows, cols));
          final exit = _exitEdgeFrom(cell, path[k + 1], rows, cols);
          final isStraight = opposite(entry) == exit;
          if (isStraight) {
            grid[cell.r][cell.c] = 'D';
          } else {
            final required = pairIndex('A', entry, exit) >= 0 ? 'A' : 'B';
            if (grid[cell.r][cell.c] != 'A' && grid[cell.r][cell.c] != 'B') {
              grid[cell.r][cell.c] = _rand.nextDouble() < 0.5 ? 'A' : 'B';
            }
            if (grid[cell.r][cell.c] != required) chainMinTaps++;
            turnCells.add((r: cell.r, c: cell.c, required: required));
          }
        }

        // garante que nenhuma cadeia já nasça conectada pelo caminho
        // pretendido — força pelo menos 1 toque
        if (chainMinTaps == 0) {
          if (turnCells.isNotEmpty) {
            final t = turnCells[(_rand.nextDouble() * turnCells.length).floor()];
            grid[t.r][t.c] = t.required == 'A' ? 'B' : 'A';
          } else {
            initialStartDir =
                (requiredStartDir + 1 + (_rand.nextDouble() * 3).floor()) % 4;
          }
          chainMinTaps = 1;
        }
        minTaps += chainMinTaps;

        chains.add(Chain(
            start: start,
            end: end,
            color: chainColors[i % chainColors.length],
            path: path,
            startDir: initialStartDir));
      }

      // 3. custo real: pode existir uma rota alternativa (não a
      //    intencional) que resolve alguma cadeia mais barato do que o
      //    `chainMinTaps` heurístico calculado acima — o tabuleiro é
      //    toroidal (as bordas se conectam) e as células de preenchimento
      //    são sorteadas soltas, então atalhos acontecem. Em vez de tentar
      //    evitar todo atalho (impraticável nos tabuleiros maiores — quase
      //    sempre existe algum), o piso/teto e o número mostrado ao
      //    jogador passam a valer sobre esse custo real, não o da rota
      //    pretendida — assim a fase nunca anuncia mais toques do que o
      //    realmente necessário.
      final realPerChain = [
        for (final ch in chains) _realMinTapsForChain(ch, chains, grid, rows, cols)
      ];
      final realMinTaps = realPerChain.fold(0, (a, b) => a + b);
      // Uma cadeia já nascer resolvida (custo real 0) é o único caso
      // sempre rejeitado — sensação de vitória de graça antes de tocar.
      final anyChainAlreadySolved = realPerChain.any((v) => v == 0);

      final maxTapsAttempt = realMinTaps +
          [3, (realMinTaps * 0.5).ceil()].reduce((a, b) => a > b ? a : b);

      // Quanto essa tentativa fica fora da faixa aceitável (piso de
      // minTaps por baixo, teto de maxTaps por cima) — 0 = dentro dos dois.
      final violation = (minTapsFloorForLevel - realMinTaps).clamp(0, 1 << 30) +
          (maxTapsAttempt - kMaxAcceptableTaps).clamp(0, 1 << 30);

      // Guarda a melhor tentativa válida até agora, caso nenhuma dentro do
      // orçamento de tentativas fique dentro da faixa.
      if (!anyChainAlreadySolved && violation < bestViolation) {
        bestGrid = grid;
        bestChains = chains;
        bestMinTaps = realMinTaps;
        bestViolation = violation;
      }

      if (!anyChainAlreadySolved && violation == 0) {
        minTaps = realMinTaps;
        break;
      }
      if (genAttempt >= maxGenAttempts) {
        // Não achou nenhuma dentro da faixa: fica com a melhor encontrada,
        // em vez de aceitar a última tentativa (que pode ter sido pior).
        if (bestGrid != null) {
          grid = bestGrid;
          chains = bestChains!;
          minTaps = bestMinTaps;
        } else {
          minTaps = realMinTaps;
        }
        break;
      }
    }

    final maxTapsRaw =
        minTaps + [3, (minTaps * 0.5).ceil()].reduce((a, b) => a > b ? a : b);
    final maxTaps = maxTapsRaw < kMinMaxTaps ? kMinMaxTaps : maxTapsRaw;
    return GameBoard._(rows, cols, grid, chains, minTaps, maxTaps);
  }
}

/// Um traço (célula + idx) reivindicado por uma cadeia ao longo do seu
/// caminho resolvido — ver [resolveChains].
class ChainStep {
  final String key;
  final int idx;
  const ChainStep(this.key, this.idx);

  @override
  bool operator ==(Object other) =>
      other is ChainStep && other.key == key && other.idx == idx;
  @override
  int get hashCode => Object.hash(key, idx);
}

/// Caminho resolvido de uma cadeia e se ela chega ao próprio fim.
typedef ChainResolution = ({List<ChainStep> steps, bool success});

/// Resolve o caminho de todas as cadeias de [board], em ordem de índice:
/// cada uma reivindica os traços (célula, idx) que atravessa, e a primeira
/// a alcançar um traço fica dona dele — outra cadeia que precisaria do mesmo
/// traço PARA ali (encontro). Uma cadeia também para se entra em laço ou
/// alcança um início/fim que não é o seu próprio fim. Usado pela partida e
/// pelas cenas do tutorial.
List<ChainResolution> resolveChains(GameBoard board) {
  final claims = <String, Map<int, int>>{};
  return [
    for (var i = 0; i < board.chains.length; i++)
      _resolveChain(board, i, claims),
  ];
}

ChainResolution _resolveChain(
    GameBoard board, int chainIdx, Map<String, Map<int, int>> claims) {
  final rows = board.rows;
  final cols = board.cols;
  final ch = board.chains[chainIdx];
  final d0 = exitToDelta[ch.startDir]!;
  var cur =
      Pos((ch.start.r + d0[0] + rows) % rows, (ch.start.c + d0[1] + cols) % cols);
  var entry = opposite(ch.startDir);
  final steps = <ChainStep>[];
  final seenStates = <String>{};

  while (true) {
    final isOwnEndCell = cur.r == ch.end.r && cur.c == ch.end.c;
    if (isOwnEndCell) return (steps: steps, success: true);
    if (board.chains.any((c) => c.end.r == cur.r && c.end.c == cur.c)) {
      return (steps: steps, success: false);
    }
    if (board.chains.any((c) => c.start.r == cur.r && c.start.c == cur.c)) {
      return (steps: steps, success: false);
    }

    final type = board.grid[cur.r][cur.c];
    final exit = getExit(type, entry)!;
    final pIdx = pairIndex(type, entry, exit);
    final key = cur.key;

    final owner = claims[key]?[pIdx];
    if (owner != null && owner != chainIdx) {
      // Outra cadeia já reivindicou este traço — encontro: para aqui.
      return (steps: steps, success: false);
    }

    final stateKey = '$key,$entry';
    if (seenStates.contains(stateKey)) return (steps: steps, success: false);
    seenStates.add(stateKey);

    (claims[key] ??= {})[pIdx] = chainIdx;
    steps.add(ChainStep(key, pIdx));

    final d = exitToDelta[exit]!;
    cur = Pos((cur.r + d[0] + rows) % rows, (cur.c + d[1] + cols) % cols);
    entry = opposite(exit);
  }
}
