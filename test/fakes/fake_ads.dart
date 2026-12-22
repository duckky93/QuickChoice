import 'dart:async';

import 'package:quick_choice/src/ads/interstitial_ads.dart';

/// An ad source the test drives: [close] ends the ad being shown.
class FakeAds implements InterstitialAds {
  bool ready = true;
  bool showSucceeds = true;
  int preloads = 0;
  int shows = 0;
  Completer<bool>? showing;

  @override
  bool get isReady => ready;

  @override
  void preload() => preloads++;

  @override
  Future<bool> show() {
    shows++;
    ready = false;
    showing = Completer<bool>();
    return showing!.future;
  }

  void close() => showing!.complete(showSucceeds);
}
