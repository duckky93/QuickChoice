import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/src/ads/ad_policy.dart';

void main() {
  late Duration time;
  late AdPolicy policy;

  setUp(() {
    time = Duration.zero;
    policy = AdPolicy(
      roundsBetweenAds: 3,
      minInterval: const Duration(minutes: 2),
      clock: () => time,
    );
  });

  void rounds(int n) {
    for (var i = 0; i < n; i++) {
      policy.recordRound();
    }
  }

  test('no ad until enough rounds have been played', () {
    time = const Duration(minutes: 10);
    rounds(2);
    expect(policy.isDue, isFalse);
    rounds(1);
    expect(policy.isDue, isTrue);
  });

  test('no ad in the first minutes after the app starts', () {
    rounds(10);
    time = const Duration(minutes: 1, seconds: 59);
    expect(policy.isDue, isFalse);
    time = const Duration(minutes: 2);
    expect(policy.isDue, isTrue);
  });

  test('after an ad, both the rounds and the time start over', () {
    time = const Duration(minutes: 5);
    rounds(3);
    policy.recordAdShown();
    expect(policy.roundsSinceAd, 0);

    rounds(3);
    time += const Duration(minutes: 1);
    expect(policy.isDue, isFalse, reason: 'only 1 minute since the last ad');
    time += const Duration(minutes: 1);
    expect(policy.isDue, isTrue);
  });
}
