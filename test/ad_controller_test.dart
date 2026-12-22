import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/src/ads/ad_controller.dart';
import 'package:quick_choice/src/ads/ad_policy.dart';
import 'package:quick_choice/src/ads/interstitial_ads.dart';

import 'fakes/fake_ads.dart';

void main() {
  late Duration time;
  late FakeAds ads;
  late AdPolicy policy;
  late AdController controller;
  late Completer<void> notice;

  setUp(() {
    time = const Duration(minutes: 10);
    ads = FakeAds();
    policy = AdPolicy(
      roundsBetweenAds: 2,
      minInterval: Duration.zero,
      clock: () => time,
    );
    controller = AdController(
      ads: ads,
      policy: policy,
      wait: (_) => (notice = Completer<void>()).future,
    );
  });

  test(
    'announces the break, then shows the ad, then lets play resume',
    () async {
      await controller.roundFinished();
      expect(controller.onBreak, isFalse, reason: 'first round: not due yet');

      final breakDone = controller.roundFinished();
      expect(controller.onBreak, isTrue);
      expect(ads.shows, 0, reason: 'the ad waits for the notice');

      notice.complete();
      await pumpEventQueue();
      expect(ads.shows, 1);
      expect(
        controller.onBreak,
        isTrue,
        reason: 'touches stay off during the ad',
      );

      ads.close();
      await breakDone;
      expect(controller.onBreak, isFalse);
      expect(policy.roundsSinceAd, 0);
      expect(ads.preloads, 1, reason: 'the next ad loads after one is shown');
    },
  );

  test(
    'no break when the ad is not loaded; it starts loading instead',
    () async {
      ads.ready = false;
      await controller.roundFinished();
      await controller.roundFinished();
      expect(controller.onBreak, isFalse);
      expect(ads.shows, 0);
      expect(ads.preloads, 2, reason: 'retried after every round');
      expect(policy.isDue, isTrue, reason: 'the next round break tries again');
    },
  );

  test('an ad that fails to show does not count as shown', () async {
    ads.showSucceeds = false;
    await controller.roundFinished();
    final breakDone = controller.roundFinished();
    notice.complete();
    await pumpEventQueue();
    ads.close();
    await breakDone;
    expect(controller.onBreak, isFalse);
    expect(policy.roundsSinceAd, 2);
  });

  test('rounds finishing during a break do not start another', () async {
    await controller.roundFinished();
    final breakDone = controller.roundFinished();
    await controller.roundFinished();
    notice.complete();
    await pumpEventQueue();
    expect(ads.shows, 1);
    ads.close();
    await breakDone;
  });

  test('NoAds never takes a break', () async {
    final noAds = AdController(ads: const NoAds(), policy: policy);
    for (var i = 0; i < 5; i++) {
      await noAds.roundFinished();
    }
    expect(noAds.onBreak, isFalse);
  });
}
