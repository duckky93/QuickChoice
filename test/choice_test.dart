import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/src/game/choice.dart';
import 'package:quick_choice/src/game/game_settings.dart';

void main() {
  final ids = [3, 7, 11, 12, 20];

  test('chooser picks exactly the requested number of distinct winners', () {
    for (var seed = 0; seed < 50; seed++) {
      for (var winners = 1; winners < ids.length; winners++) {
        final result = decide(
          ids,
          GameSettings(winners: winners),
          Random(seed),
        ) as WinnersResult;
        expect(result.winners, hasLength(winners));
        expect(ids, containsAll(result.winners));
      }
    }
  });

  test('chooser gives every finger a chance to win', () {
    final seen = <int>{};
    for (var seed = 0; seed < 200; seed++) {
      seen.addAll(
        (decide(
          ids,
          const GameSettings(),
          Random(seed),
        ) as WinnersResult).winners,
      );
    }
    expect(seen, ids.toSet());
  });

  test('teams are balanced and cover every finger', () {
    for (var seed = 0; seed < 50; seed++) {
      for (var teams = 2; teams <= ids.length; teams++) {
        final result = decide(
          ids,
          GameSettings(mode: GameMode.teams, teams: teams),
          Random(seed),
        ) as TeamsResult;
        expect(result.teamOf.keys.toSet(), ids.toSet());
        final sizes = List.filled(teams, 0);
        for (final team in result.teamOf.values) {
          sizes[team]++;
        }
        expect(sizes.reduce(max) - sizes.reduce(min), lessThanOrEqualTo(1));
        expect(sizes.every((s) => s > 0), isTrue);
      }
    }
  });

  test('order ranks every finger exactly once, 1 to n', () {
    final result = decide(
      ids,
      const GameSettings(mode: GameMode.order),
      Random(1),
    ) as OrderResult;
    expect(result.order.toSet(), ids.toSet());
    expect(ids.map(result.rankOf).toSet(), {
      for (var i = 1; i <= ids.length; i++) i,
    });
  });

  test('stepper stays within bounds', () {
    var s = const GameSettings();
    expect(s.canDecrement, isFalse);
    s = s.withCountDelta(-1);
    expect(s.winners, GameSettings.minWinners);
    for (var i = 0; i < 10; i++) {
      s = s.withCountDelta(1);
    }
    expect(s.winners, GameSettings.maxWinners);
    expect(s.canIncrement, isFalse);
    expect(s.minFingers, GameSettings.maxWinners + 1);
  });

  test('a 5-touch device caps winners at 4 and teams at 5', () {
    var s = const GameSettings(winners: 5).withTouchLimit(5);
    expect(s.winners, 4, reason: '5 winners need 6 fingers');
    expect(s.canIncrement, isFalse);
    expect(s.withCountDelta(1).winners, 4);
    expect(s.minFingers, 5);

    s = s.copyWith(mode: GameMode.teams, teams: 5);
    expect(s.teams, 5);
    expect(s.canIncrement, isFalse);

    final unlimited = s.withTouchLimit(null).copyWith(mode: GameMode.chooser);
    expect(unlimited.winnersCap, GameSettings.maxWinners);
    expect(unlimited.withCountDelta(1).winners, 5);
  });

  test('only phone-sized iOS screens get a touch limit', () {
    expect(touchLimitFor(isIOS: true, shortestSide: 390), 5);
    expect(touchLimitFor(isIOS: true, shortestSide: 820), isNull);
    expect(touchLimitFor(isIOS: false, shortestSide: 390), isNull);
  });
}
