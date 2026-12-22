/// Decides when an interstitial may be shown: only after several rounds and
/// a minimum time since the last ad (or since the app started), so ads stay
/// a short break between games rather than an interruption.
class AdPolicy {
  AdPolicy({
    this.roundsBetweenAds = 4,
    this.minInterval = const Duration(minutes: 2),
    Duration Function()? clock,
  }) : _clock = clock ?? _stopwatchClock() {
    // The app starting counts as the last ad: none in its first minutes.
    _lastAdAt = _clock();
  }

  static Duration Function() _stopwatchClock() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }

  final int roundsBetweenAds;
  final Duration minInterval;
  final Duration Function() _clock;

  late Duration _lastAdAt;
  int _roundsSinceAd = 0;

  int get roundsSinceAd => _roundsSinceAd;

  bool get isDue =>
      _roundsSinceAd >= roundsBetweenAds && _clock() - _lastAdAt >= minInterval;

  void recordRound() => _roundsSinceAd++;

  void recordAdShown() {
    _roundsSinceAd = 0;
    _lastAdAt = _clock();
  }
}
