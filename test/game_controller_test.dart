import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/src/game/choice.dart';
import 'package:quick_choice/src/game/game_controller.dart';
import 'package:quick_choice/src/game/game_settings.dart';

void main() {
  late Duration time;
  late List<GameEvent> events;
  late GameController c;

  const hold = Duration(seconds: 2);

  void advance(Duration d) {
    time += d;
    c.tick();
  }

  setUp(() {
    time = Duration.zero;
    events = [];
    c = GameController(
      clock: () => time,
      random: Random(42),
      holdDuration: hold,
      onEvent: events.add,
    );
  });

  test('a single finger never triggers a choice', () {
    c.pointerDown(1, const Offset(10, 10));
    expect(c.phase, GamePhase.waiting);
    expect(c.hasEnoughFingers, isFalse);
    advance(const Duration(seconds: 10));
    expect(c.phase, GamePhase.waiting);
    expect(c.countdownProgress, 0);
  });

  test('two fingers held still are decided after the hold time', () {
    c.pointerDown(1, const Offset(10, 10));
    c.pointerDown(2, const Offset(100, 100));
    advance(const Duration(seconds: 1));
    expect(c.countdownProgress, closeTo(0.5, 1e-9));
    expect(c.phase, GamePhase.waiting);
    advance(const Duration(seconds: 1));
    expect(c.phase, GamePhase.result);
    final result = c.result as WinnersResult;
    expect(result.winners, hasLength(1));
    expect(events.last, GameEvent.chosen);
  });

  test('moving does not restart the countdown, adding or lifting does', () {
    c.pointerDown(1, const Offset(10, 10));
    c.pointerDown(2, const Offset(100, 100));
    advance(const Duration(milliseconds: 1500));
    c.pointerMove(1, const Offset(20, 20));
    expect(c.countdownProgress, closeTo(0.75, 1e-9));

    c.pointerDown(3, const Offset(200, 200));
    expect(c.countdownProgress, 0);
    advance(const Duration(milliseconds: 1500));
    c.pointerUp(3);
    expect(c.countdownProgress, 0);
    expect(c.fingerCount, 2);
    expect(c.ghosts, hasLength(1));
    advance(hold);
    expect(c.phase, GamePhase.result);
  });

  test('late fingers are ignored and the round ends when all lift', () {
    c.pointerDown(1, const Offset(10, 10));
    c.pointerDown(2, const Offset(100, 100));
    advance(hold);
    expect(c.phase, GamePhase.result);

    c.pointerDown(9, const Offset(50, 50));
    expect(c.fingerCount, 2);
    c.pointerUp(9);

    c.pointerUp(1);
    expect(c.phase, GamePhase.result);
    expect(c.fingerCount, 2, reason: 'lifted fingers keep showing the result');
    c.pointerUp(2);
    expect(c.phase, GamePhase.finishing);
    advance(c.finishDuration);
    expect(c.phase, GamePhase.idle);
    expect(c.fingerCount, 0);
    expect(c.result, isNull);
    expect(c.needsTicking, isFalse);
  });

  test('touching while the result fades out starts a new round', () {
    c.pointerDown(1, const Offset(10, 10));
    c.pointerDown(2, const Offset(100, 100));
    advance(hold);
    c.pointerUp(1);
    c.pointerUp(2);
    expect(c.phase, GamePhase.finishing);
    c.pointerDown(5, const Offset(30, 30));
    expect(c.phase, GamePhase.waiting);
    expect(c.fingerCount, 1);
    expect(c.result, isNull);
  });

  test('teams mode needs as many fingers as teams', () {
    c.settings = const GameSettings(mode: GameMode.teams, teams: 3);
    c.pointerDown(1, const Offset(10, 10));
    c.pointerDown(2, const Offset(20, 20));
    advance(hold * 2);
    expect(c.phase, GamePhase.waiting);
    c.pointerDown(3, const Offset(30, 30));
    advance(hold);
    expect(c.phase, GamePhase.result);
    expect((c.result as TeamsResult).teamOf.values.toSet(), {0, 1, 2});
  });

  test('every finger gets a different color', () {
    for (var i = 0; i < 6; i++) {
      c.pointerDown(i, Offset(i * 10, 0));
    }
    expect(c.fingers.map((f) => f.color).toSet(), hasLength(6));
  });

  group('touch limit', () {
    void putDown(int n) {
      for (var i = 1; i <= n; i++) {
        c.pointerDown(i, Offset(i * 40, 100));
      }
    }

    test('all touches cancelled at once shows the notice, then hides it', () {
      c.settings = const GameSettings().withTouchLimit(5);
      putDown(5);
      for (var i = 1; i <= 5; i++) {
        c.pointerCancel(i);
      }
      expect(c.fingerCount, 0);
      expect(c.showTooManyFingers, isTrue);
      expect(events.last, GameEvent.tooManyFingers);
      expect(c.needsTicking, isTrue);

      advance(c.noticeDuration);
      expect(c.showTooManyFingers, isFalse);
      advance(c.ghostDuration);
      expect(c.needsTicking, isFalse);
    });

    test('a new finger hides the notice and starts a round', () {
      c.settings = const GameSettings().withTouchLimit(5);
      putDown(5);
      for (var i = 1; i <= 5; i++) {
        c.pointerCancel(i);
      }
      c.pointerDown(9, const Offset(10, 10));
      expect(c.showTooManyFingers, isFalse);
      expect(c.phase, GamePhase.waiting);
    });

    test('fewer cancels than the limit are not the 6th-finger case', () {
      c.settings = const GameSettings().withTouchLimit(5);
      putDown(3);
      for (var i = 1; i <= 3; i++) {
        c.pointerCancel(i);
      }
      expect(c.showTooManyFingers, isFalse);
    });

    test('cancels spread out in time are not one burst', () {
      c.settings = const GameSettings().withTouchLimit(5);
      putDown(5);
      for (var i = 1; i <= 5; i++) {
        c.pointerCancel(i);
        time += const Duration(milliseconds: 500);
      }
      expect(c.showTooManyFingers, isFalse);
    });

    test('devices without a limit never show the notice', () {
      putDown(5);
      for (var i = 1; i <= 5; i++) {
        c.pointerCancel(i);
      }
      expect(c.showTooManyFingers, isFalse);
    });

    test('cancelling during the result ends the round like lifting', () {
      c.settings = const GameSettings().withTouchLimit(5);
      putDown(5);
      advance(hold);
      expect(c.phase, GamePhase.result);
      for (var i = 1; i <= 5; i++) {
        c.pointerCancel(i);
      }
      expect(c.phase, GamePhase.finishing);
      expect(c.showTooManyFingers, isTrue);
    });
  });

  test(
    'roundFinished fires once, when the last finger lifts after a result',
    () {
      final seen = <GameEvent>[];
      c.addEventListener(seen.add);
      c.pointerDown(1, const Offset(10, 10));
      c.pointerDown(2, const Offset(100, 100));
      advance(hold);
      c.pointerUp(1);
      expect(seen, isNot(contains(GameEvent.roundFinished)));
      c.pointerUp(2);
      expect(seen.where((e) => e == GameEvent.roundFinished), hasLength(1));
      advance(c.finishDuration);
      expect(seen.where((e) => e == GameEvent.roundFinished), hasLength(1));
      expect(
        events,
        contains(GameEvent.roundFinished),
        reason: 'onEvent sees it too',
      );
    },
  );

  test('lifting fingers before a result is not a finished round', () {
    final seen = <GameEvent>[];
    c.addEventListener(seen.add);
    c.pointerDown(1, const Offset(10, 10));
    c.pointerDown(2, const Offset(100, 100));
    c.pointerUp(1);
    c.pointerUp(2);
    expect(seen, isNot(contains(GameEvent.roundFinished)));
  });
}
