import 'package:flutter/foundation.dart';

import 'ad_policy.dart';
import 'interstitial_ads.dart';

/// Runs the ad break between rounds.
///
/// When a round finishes and [policy] says an ad is due, [onBreak] turns on
/// first: the screen announces the break and stops taking touches, so no
/// one starting the next round taps the ad by accident. After
/// [noticeDuration] the interstitial is shown; touches come back when it
/// closes.
class AdController extends ChangeNotifier {
  AdController({
    required this.ads,
    required this.policy,
    this.noticeDuration = const Duration(seconds: 2),
    Future<void> Function(Duration duration)? wait,
  }) : _wait = wait ?? Future<void>.delayed;

  final InterstitialAds ads;
  final AdPolicy policy;
  final Duration noticeDuration;
  final Future<void> Function(Duration duration) _wait;

  bool _onBreak = false;
  bool _disposed = false;

  /// True from the break announcement until the ad is closed.
  bool get onBreak => _onBreak;

  /// Call when everyone has lifted their fingers after a result.
  Future<void> roundFinished() async {
    policy.recordRound();
    if (_onBreak) return;
    if (!ads.isReady) {
      // Retry after every round, not only when an ad is due, so a failed
      // load has recovered by then.
      ads.preload();
      return;
    }
    if (!policy.isDue) return;
    _setOnBreak(true);
    try {
      await _wait(noticeDuration);
      if (_disposed) return;
      if (await ads.show()) policy.recordAdShown();
    } finally {
      _setOnBreak(false);
      ads.preload();
    }
  }

  void _setOnBreak(bool value) {
    _onBreak = value;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
