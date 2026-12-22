/// A source of full-screen ads, so the game can be built and tested without
/// the ad SDK.
abstract interface class InterstitialAds {
  /// True when an ad is loaded and [show] can display it at once.
  bool get isReady;

  /// Starts loading an ad if none is loaded or loading.
  void preload();

  /// Shows the loaded ad. Completes when it is closed: true if it was
  /// shown, false if there was none or it failed to show.
  Future<bool> show();
}

/// No ads: used in tests, on unsupported platforms, and if ads are off.
class NoAds implements InterstitialAds {
  const NoAds();

  @override
  bool get isReady => false;

  @override
  void preload() {}

  @override
  Future<bool> show() async => false;
}
