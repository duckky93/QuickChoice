import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/src/ads/admob_interstitials.dart';

void main() {
  late List<String> calls;
  late Future<bool> Function() consent;
  late Future<void> Function() initialize;
  late void Function(Object error) failLoad;
  late AdMobInterstitials ads;

  setUp(() {
    calls = [];
    consent = () async => true;
    initialize = () async {};
    ads = AdMobInterstitials(
      adUnitId: 'test',
      gatherConsent: () {
        calls.add('consent');
        return consent();
      },
      initialize: () {
        calls.add('init');
        return initialize();
      },
      load: ({required onLoaded, required onFailed}) {
        calls.add('load');
        failLoad = onFailed;
      },
    );
  });

  test('asks for consent, starts the SDK, then loads', () async {
    await ads.start();
    expect(calls, ['consent', 'init', 'load']);
    ads.preload();
    expect(calls, hasLength(3), reason: 'already loading');
  });

  test('requests nothing without consent, and asks again later', () async {
    consent = () async => false;
    await ads.start();
    expect(calls, ['consent']);

    consent = () async => true;
    ads.preload();
    await pumpEventQueue();
    expect(calls, ['consent', 'consent', 'init', 'load']);
  });

  test('recovers after consent or the SDK start throws', () async {
    consent = () async => throw Exception('offline');
    await ads.start();
    consent = () async => true;
    initialize = () async => throw Exception('offline');
    await ads.start();
    expect(calls, ['consent', 'consent', 'init']);

    initialize = () async {};
    ads.preload();
    await pumpEventQueue();
    expect(calls.last, 'load');
  });

  test('a failed load is retried on the next preload', () async {
    await ads.start();
    failLoad(Exception('no fill'));
    expect(ads.isReady, isFalse);
    ads.preload();
    expect(calls.where((c) => c == 'load'), hasLength(2));
  });

  test('preloads during a slow start do not start twice', () async {
    ads.start();
    ads.preload();
    ads.preload();
    await pumpEventQueue();
    expect(calls, ['consent', 'init', 'load']);
  });
}
