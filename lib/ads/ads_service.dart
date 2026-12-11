import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show ValueNotifier, kDebugMode;
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// IDs DE TESTE oficiais do Google — usados sempre em debug (inclusive ao
/// instalar no celular pra testar), pra nunca gerar impressão/clique real
/// durante o desenvolvimento (falta grave de política do AdMob, que pode
/// banir a conta).
const _kTestRewardedUnitId = 'ca-app-pub-3940256099942544/5224354917';
const _kTestBannerUnitId = 'ca-app-pub-3940256099942544/6300978111';

/// IDs REAIS das unidades do Arc Chain na conta AdMob — usados só em
/// release. Enquanto estiverem vazios, a release também usa os de teste
/// (seguro, só não gera receita). O APPLICATION_ID correspondente fica no
/// AndroidManifest.xml.
const _kRealRewardedUnitId = '';
const _kRealBannerUnitId = '';

final kAdMobRewardedUnitId = kDebugMode || _kRealRewardedUnitId.isEmpty
    ? _kTestRewardedUnitId
    : _kRealRewardedUnitId;
final kAdMobBannerUnitId = kDebugMode || _kRealBannerUnitId.isEmpty
    ? _kTestBannerUnitId
    : _kRealBannerUnitId;

/// Anúncios (porte do ARCO): rewarded (+toques na derrota, paradas de vídeo
/// do mapa) e banner no topo da tela de jogo. Sem anúncio carregado (sem
/// rede, por exemplo) o vídeo simplesmente não está disponível — não há
/// contagem simulada que conceda a recompensa de graça.
class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  static final bool _isTestEnv =
      Platform.environment.containsKey('FLUTTER_TEST');

  /// SDK disponível (fora do ambiente `flutter test`).
  bool get adsAvailable => !_isTestEnv;

  RewardedAd? _loadedAd;
  bool _initialized = false;

  /// Verdadeiro quando há um rewarded carregado e pronto pra exibir — a UI
  /// esmaece o botão de vídeo enquanto for falso.
  final ValueNotifier<bool> rewardedReady = ValueNotifier<bool>(false);

  RewardedAd? get _loaded => _loadedAd;
  set _loaded(RewardedAd? ad) {
    _loadedAd = ad;
    rewardedReady.value = ad != null;
  }

  /// Inicializa o SDK e pré-carrega o primeiro rewarded. Roda o fluxo de
  /// consentimento (UMP) ANTES de inicializar o SDK — ordem exigida pelo
  /// Google: o SDK lê o consentimento já resolvido quando inicializa.
  Future<void> init() async {
    if (!adsAvailable || _initialized) return;
    _initialized = true;
    try {
      await _requestConsent();
      await MobileAds.instance.initialize();
      _preload();
    } catch (_) {
      // SDK indisponível: sem rewarded (o vídeo fica indisponível).
    }
  }

  /// Google User Messaging Platform (UMP): atualiza o status de
  /// consentimento e mostra o formulário só se ele for exigido (jogador no
  /// EEE/Reino Unido — fora dessas regiões não mostra nada). Nunca bloqueia
  /// o app: qualquer falha só significa seguir com o consentimento salvo.
  Future<void> _requestConsent() async {
    final params = ConsentRequestParameters(
      consentDebugSettings: kDebugMode
          ? ConsentDebugSettings(
              // Força a Europa em debug pra dar pra testar o formulário.
              // Num celular físico isso só vale com o ID hashado dele em
              // `testIdentifiers` (aparece no logcat, tag
              // "UserMessagingPlatform"); emuladores já contam como teste.
              debugGeography: DebugGeography.debugGeographyEea,
              testIdentifiers: const [],
            )
          : null,
    );
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      params,
      () async {
        try {
          if (await ConsentInformation.instance.isConsentFormAvailable()) {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          }
        } catch (_) {
          // Formulário indisponível: segue com o consentimento que já havia.
        } finally {
          if (!done.isCompleted) done.complete();
        }
      },
      (_) {
        // Sem rede etc.: segue com o que estava salvo de outra sessão.
        if (!done.isCompleted) done.complete();
      },
    );
    await done.future;
  }

  /// Um carregamento por vez: toques repetidos sem anúncio pronto disparavam
  /// vários `load` em paralelo, e o 2º anúncio carregado sobrescrevia o 1º
  /// sem `dispose` (objeto nativo vazado).
  bool _loading = false;

  /// Pede um rewarded se não houver um pronto nem carregando (ex.: ao abrir
  /// o diálogo de derrota, pra dar tempo de carregar antes do toque).
  void ensureLoaded() {
    if (adsAvailable && _initialized) _preload();
  }

  void _preload() {
    if (_loading || _loaded != null) return;
    _loading = true;
    try {
      RewardedAd.load(
        adUnitId: kAdMobRewardedUnitId,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _loading = false;
            _loaded = ad;
          },
          onAdFailedToLoad: (_) {
            _loading = false;
            _loaded = null;
          },
        ),
      );
    } catch (_) {
      _loading = false; // não trava os próximos pedidos
    }
  }

  /// Mostra o rewarded. Retorna true/false (recompensa ganha ou não) ou
  /// **null** quando não há anúncio disponível — inclusive quando o anúncio
  /// carregado falha ao EXIBIR (expirado, sem rede na hora). Em `null` o
  /// chamador não concede nada; tenta recarregar pra próxima.
  Future<bool?> showRewarded() async {
    if (!adsAvailable) return null;
    final ad = _loaded;
    if (ad == null) {
      _preload();
      return null;
    }
    _loaded = null;
    var earned = false;
    var failedToShow = false;
    final done = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!done.isCompleted) done.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        // Não é "assistiu e não ganhou" (false): é indisponível (null).
        failedToShow = true;
        ad.dispose();
        if (!done.isCompleted) done.complete();
      },
    );
    try {
      await ad.show(onUserEarnedReward: (_, _) => earned = true);
      await done.future;
    } catch (_) {
      _preload();
      return null;
    }
    _preload();
    if (failedToShow) return null;
    return earned;
  }
}
