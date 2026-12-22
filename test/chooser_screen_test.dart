import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quick_choice/main.dart';
import 'package:quick_choice/src/ads/ad_controller.dart';
import 'package:quick_choice/src/ads/ad_policy.dart';
import 'package:quick_choice/src/game/choice.dart';
import 'package:quick_choice/src/game/game_controller.dart';
import 'package:quick_choice/src/game/game_settings.dart';
import 'package:quick_choice/src/ui/chooser_screen.dart';

import 'fakes/fake_ads.dart';

void main() {
  testWidgets('app starts on the idle screen with the settings bar', (
    tester,
  ) async {
    await tester.pumpWidget(const QuickChoiceApp());
    expect(find.text('Choose'), findsOneWidget);
    expect(find.text('Teams'), findsOneWidget);
    expect(find.text('Order'), findsOneWidget);
    expect(find.textContaining('One will be chosen'), findsOneWidget);
  });

  testWidgets('settings bar switches mode and steps the count', (tester) async {
    final controller = GameController();
    await tester.pumpWidget(
      MaterialApp(home: ChooserScreen(controller: controller)),
    );

    await tester.tap(find.text('Teams'));
    await tester.pump();
    expect(controller.settings.mode, GameMode.teams);
    expect(find.text('2 teams'), findsOneWidget);

    await tester.tap(find.byTooltip('More'));
    await tester.pump();
    expect(controller.settings.teams, 3);
    expect(find.text('3 teams'), findsOneWidget);
    expect(
      controller.fingerCount,
      0,
      reason: 'taps on the settings bar are not fingers',
    );
  });

  testWidgets('two held fingers produce a winner', (tester) async {
    var time = Duration.zero;
    final controller = GameController(clock: () => time, random: Random(1));
    await tester.pumpWidget(
      MaterialApp(home: ChooserScreen(controller: controller)),
    );

    final a = await tester.startGesture(const Offset(100, 400), pointer: 1);
    final b = await tester.startGesture(const Offset(300, 500), pointer: 2);
    expect(controller.fingerCount, 2);

    time += controller.holdDuration;
    await tester.pump(const Duration(milliseconds: 16));
    expect(controller.phase, GamePhase.result);
    expect(controller.result, isA<WinnersResult>());

    await a.up();
    await b.up();
    expect(controller.phase, GamePhase.finishing);
    time += controller.finishDuration;
    await tester.pump(const Duration(milliseconds: 16));
    expect(controller.phase, GamePhase.idle);
  });

  void useIPhoneScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  final iOS = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets('on an iPhone the stepper stops at 4 winners', (tester) async {
    useIPhoneScreen(tester);

    final controller = GameController();
    await tester.pumpWidget(
      MaterialApp(home: ChooserScreen(controller: controller)),
    );
    expect(controller.settings.touchLimit, 5);

    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byTooltip('More'));
      await tester.pump();
    }
    expect(controller.settings.winners, 4);
    expect(find.text('4 winners'), findsOneWidget);
  }, variant: iOS);

  testWidgets('the notice appears when the phone drops every touch', (
    tester,
  ) async {
    useIPhoneScreen(tester);
    var time = Duration.zero;
    final controller = GameController(clock: () => time);
    await tester.pumpWidget(
      MaterialApp(home: ChooserScreen(controller: controller)),
    );
    expect(controller.settings.touchLimit, 5);

    final gestures = [
      for (var i = 1; i <= 5; i++)
        await tester.startGesture(Offset(60.0 * i, 400), pointer: i),
    ];
    for (final g in gestures) {
      await g.cancel();
    }
    await tester.pump();
    expect(find.textContaining('only track 5 fingers'), findsOneWidget);

    time += controller.noticeDuration + controller.ghostDuration;
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.textContaining('only track 5 fingers'), findsNothing);
  }, variant: iOS);

  testWidgets('a due ad covers the screen after a round and blocks touches', (
    tester,
  ) async {
    var time = const Duration(minutes: 10);
    final ads = FakeAds();
    final adController = AdController(
      ads: ads,
      policy: AdPolicy(
        roundsBetweenAds: 1,
        minInterval: Duration.zero,
        clock: () => time,
      ),
    );
    final controller = GameController(clock: () => time, random: Random(1));
    await tester.pumpWidget(
      MaterialApp(
        home: ChooserScreen(controller: controller, adController: adController),
      ),
    );

    final a = await tester.startGesture(const Offset(100, 400), pointer: 1);
    final b = await tester.startGesture(const Offset(300, 500), pointer: 2);
    time += controller.holdDuration;
    await tester.pump(const Duration(milliseconds: 16));
    await a.up();
    await b.up();
    await tester.pump();
    expect(find.text('Short ad break'), findsOneWidget);

    await tester.tapAt(const Offset(200, 300));
    expect(controller.fingerCount, 2, reason: 'no new finger joined');
    expect(controller.phase, GamePhase.finishing);

    await tester.pump(adController.noticeDuration);
    expect(ads.shows, 1);
    ads.close();
    await tester.pump();
    expect(find.text('Short ad break'), findsNothing);
  });
}
