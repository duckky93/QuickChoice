import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'interstitial_ads.dart';

/// Loads one interstitial, then calls exactly one of the callbacks.
typedef InterstitialLoader = void Function({
  required void Function(InterstitialAd ad) onLoaded,
  required void Function(Object error) onFailed,
});

/// Interstitials from Google AdMob, after asking for consent where the law
/// requires it (Google's User Messaging Platform: GDPR and similar).
///
/// Every step can fail on a bad connection, so each [preload] picks up
/// from wherever the last attempt stopped: consent, SDK start or ad load.
class AdMobInterstitials implements InterstitialAds {
  /// [gatherConsent], [initialize] and [load] stand in for the ad SDK in
  /// tests.
  AdMobInterstitials({
    required String adUnitId,
    this.onConsentUpdated,
    Future<bool> Function()? gatherConsent,
    Future<void> Function()? initialize,
    InterstitialLoader? load,
  }) : _gatherConsent = gatherConsent ?? _umpConsent,
       _initialize = initialize ?? MobileAds.instance.initialize,
       _load = load ?? _adMobLoader(adUnitId);

  /// Called each time consent has been checked, whatever the outcome.
  final void Function()? onConsentUpdated;
  final Future<bool> Function() _gatherConsent;
  final Future<void> Function() _initialize;
  final InterstitialLoader _load;

  InterstitialAd? _ad;
  bool _starting = false;
  bool _started = false;
  bool _loading = false;

  /// Gathers consent, starts the SDK and loads the first ad. Without
  /// consent no ad is ever requested. Does nothing if already started.
  Future<void> start() async {
    if (_started || _starting) return;
    _starting = true;
    try {
      final canRequestAds = await _gatherConsent();
      onConsentUpdated?.call();
      if (!canRequestAds) {
        _log('may not request ads yet; trying again after the next round');
        return;
      }
      await _initialize();
      _started = true;
      _log('SDK started');
    } catch (error) {
      _log('start failed, trying again after the next round: $error');
    } finally {
      _starting = false;
    }
    if (_started) preload();
  }

  @override
  bool get isReady => _ad != null;

  @override
  void preload() {
    if (!_started) {
      unawaited(start());
      return;
    }
    if (_ad != null || _loading) return;
    _loading = true;
    _log('loading an interstitial');
    _load(
      onLoaded: (ad) {
        _loading = false;
        _ad = ad;
        _log('interstitial ready');
      },
      onFailed: (error) {
        _loading = false;
        _log('load failed, trying again after the next round: $error');
      },
    );
  }

  /// Call after the player changed their consent: replaces a loaded ad,
  /// which was requested under the old choice.
  void consentChanged() {
    _ad?.dispose();
    _ad = null;
    preload();
  }

  @override
  Future<bool> show() {
    final ad = _ad;
    if (ad == null) return Future.value(false);
    _ad = null;
    final closed = Completer<bool>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        closed.complete(true);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _log('show failed: $error');
        closed.complete(false);
      },
    );
    ad.show();
    return closed.future;
  }

  static Future<bool> _umpConsent() {
    final done = Completer<bool>();
    void finish(FormError? error) {
      if (error != null) {
        _log('consent error ${error.errorCode}: ${error.message}');
      }
      // After an error, this still allows ads if consent was settled before.
      done.complete(ConsentInformation.instance.canRequestAds());
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      // Shows the consent form only where it is required.
      () => ConsentForm.loadAndShowConsentFormIfRequired(finish),
      finish,
    );
    return done.future;
  }

  static InterstitialLoader _adMobLoader(String adUnitId) =>
      ({required onLoaded, required onFailed}) => InterstitialAd.load(
        adUnitId: adUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: onLoaded,
          onAdFailedToLoad: onFailed,
        ),
      );

  /// Shown by `flutter run`, in release mode too.
  static void _log(String message) => debugPrint('[ads] $message');
}
