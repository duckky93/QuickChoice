import 'package:flutter/foundation.dart' show TargetPlatform;

import 'ad_policy.dart';

/// Shows an ad after every round, to check ads on a device without waiting:
/// `flutter run --release --dart-define=ADS_EVERY_ROUND=true`.
const bool adsEveryRound = bool.fromEnvironment('ADS_EVERY_ROUND');

AdPolicy createAdPolicy() => adsEveryRound
    ? AdPolicy(roundsBetweenAds: 1, minInterval: Duration.zero)
    : AdPolicy();

const _androidInterstitialId = String.fromEnvironment(
  'ADMOB_ANDROID_INTERSTITIAL_ID',
);

/// AdMob ad unit for the between-rounds interstitial.
///
/// By default these are Google's public test IDs: they always serve test ads
/// and are safe to click, so running the app yourself never risks your
/// AdMob account. The Google Play build passes the real Android IDs from
/// store/play.json (see tool/build_play.sh); Gradle takes the app ID from
/// the same file.
String interstitialAdUnitId(
  TargetPlatform platform, {
  String androidId = _androidInterstitialId,
}) {
  if (platform == TargetPlatform.iOS) {
    return 'ca-app-pub-3940256099942544/4411468910';
  }
  return androidId.isEmpty
      ? 'ca-app-pub-3940256099942544/1033173712'
      : androidId;
}
