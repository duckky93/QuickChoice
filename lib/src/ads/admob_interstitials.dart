import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'interstitial_ads.dart';

/// Interstitials from Google AdMob, after asking for consent where the law
/// requires it (Google's User Messaging Platform: GDPR and similar).
class AdMobInterstitials implements InterstitialAds {
  AdMobInterstitials({required this.adUnitId});

  final String adUnitId;

  InterstitialAd? _ad;
  bool _loading = false;
  bool _canRequestAds = false;

  /// Gathers consent, starts the SDK and loads the first ad. Without
  /// consent no ad is ever requested.
  Future<void> start() async {
    _canRequestAds = await _gatherConsent();
    if (!_canRequestAds) return;
    await MobileAds.instance.initialize();
    preload();
  }

  static Future<bool> _gatherConsent() {
    final done = Completer<bool>();
    Future<void> finish() async {
      final canRequest = await ConsentInformation.instance.canRequestAds();
      if (!done.isCompleted) done.complete(canRequest);
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      // Shows the consent form only where it is required.
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => finish()),
      // Offline or misconfigured: fall back to consent given before.
      (_) => finish(),
    );
    return done.future;
  }

  @override
  bool get isReady => _ad != null;

  @override
  void preload() {
    if (!_canRequestAds || _ad != null || _loading) return;
    _loading = true;
    InterstitialAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _ad = ad;
        },
        onAdFailedToLoad: (error) {
          _loading = false;
          // Tried again at the next round break.
          debugPrint('Interstitial failed to load: $error');
        },
      ),
    );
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
        closed.complete(false);
      },
    );
    ad.show();
    return closed.future;
  }
}
