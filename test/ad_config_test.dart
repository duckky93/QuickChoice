import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/src/ads/ad_config.dart';

void main() {
  const testPublisher = 'ca-app-pub-3940256099942544/';

  test('uses Google test ads unless the build passes real IDs', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      expect(interstitialAdUnitId(platform), startsWith(testPublisher));
    }
  });

  test('the Android ID never reaches iOS', () {
    const id = 'ca-app-pub-1111111111111111/22';
    expect(interstitialAdUnitId(TargetPlatform.android, androidId: id), id);
    expect(
      interstitialAdUnitId(TargetPlatform.iOS, androidId: id),
      startsWith(testPublisher),
    );
  });
}
