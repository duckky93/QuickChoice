import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:quick_choice/src/ads/admob_interstitials.dart';

class _FakeAd extends Fake implements InterstitialAd {
  bool disposed = false;

  @override
  Future<void> dispose() async => disposed = true;
}

void main() {
  late List<String> calls;
  late Future<bool> Function() consent;
  late Future<void> Function() initialize;
  late void Function(InterstitialAd ad) finishLoad;
  late void Function(Object error) failLoad;
  late int consentUpdates;
  late AdMobInterstitials ads;

  setUp(() {
    calls = [];
    consentUpdates = 0;
    consent = () async => true;
    initialize = () async {};
    ads = AdMobInterstitials(
      adUnitId: 'test',
      onConsentUpdated: () => consentUpdates++,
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
        finishLoad = onLoaded;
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

  test('reports every consent check, also without consent', () async {
    consent = () async => false;
    await ads.start();
    expect(consentUpdates, 1);
    consent = () async => true;
    await ads.start();
    expect(consentUpdates, 2);
  });

  test('a consent change replaces the ad loaded before it', () async {
    await ads.start();
    final old = _FakeAd();
    finishLoad(old);
    expect(ads.isReady, isTrue);
    ads.consentChanged();
    expect(old.disposed, isTrue);
    expect(ads.isReady, isFalse);
    expect(calls.where((c) => c == 'load'), hasLength(2));
  });
}
