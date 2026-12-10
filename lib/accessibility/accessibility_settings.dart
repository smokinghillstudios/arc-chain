/// Preferências de acessibilidade — singleton simples (mesmo padrão de
/// `Sfx`/`Music`, porte do ARCO): carregado uma vez em `main.dart`, lido
/// direto pelas telas; quem muda o valor chama `setState` onde precisar.
class AccessibilitySettings {
  AccessibilitySettings._();
  static final AccessibilitySettings instance = AccessibilitySettings._();

  /// Símbolo geométrico por cor de cadeia (círculo, triângulo, quadrado,
  /// losango, cruz) nos inícios/fins do tabuleiro e nas bolinhas de cor —
  /// as cadeias se distinguem só pela cor, o que é difícil pra quem não
  /// diferencia bem algumas delas. Desligado por padrão.
  bool colorGlyphsEnabled = false;
}
