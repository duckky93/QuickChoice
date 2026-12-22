import 'package:flutter/foundation.dart' show TargetPlatform;

import 'ad_policy.dart';

/// Shows an ad after every round, to check ads on a device without waiting:
/// `flutter run --release --dart-define=ADS_EVERY_ROUND=true`.
const bool adsEveryRound = bool.fromEnvironment('ADS_EVERY_ROUND');

AdPolicy createAdPolicy() => adsEveryRound
    ? AdPolicy(roundsBetweenAds: 1, minInterval: Duration.zero)
    : AdPolicy();

/// AdMob ad unit for the between-rounds interstitial.
///
/// These are Google's public test IDs: they always serve test ads and are
/// safe to click. Before release, replace them with your own ad unit IDs
/// from the AdMob console, and the app IDs in
/// android/app/src/main/AndroidManifest.xml and ios/Runner/Info.plist.
String interstitialAdUnitId(TargetPlatform platform) =>
    platform == TargetPlatform.iOS
    ? 'ca-app-pub-3940256099942544/4411468910'
    : 'ca-app-pub-3940256099942544/1033173712';
