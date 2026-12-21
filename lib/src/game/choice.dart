import 'dart:math';

import 'game_settings.dart';

/// The outcome of a round, keyed by pointer id.
sealed class ChoiceResult {
  const ChoiceResult();
}

class WinnersResult extends ChoiceResult {
  const WinnersResult(this.winners);

  final Set<int> winners;

  bool isWinner(int id) => winners.contains(id);
}

class TeamsResult extends ChoiceResult {
  const TeamsResult(this.teamOf, this.teamCount);

  /// Pointer id to team index, 0-based.
  final Map<int, int> teamOf;
  final int teamCount;
}

class OrderResult extends ChoiceResult {
  OrderResult(this.order)
    : _rankOf = {for (var i = 0; i < order.length; i++) order[i]: i + 1};

  /// Pointer ids, first place first.
  final List<int> order;
  final Map<int, int> _rankOf;

  /// 1-based rank of [id].
  int rankOf(int id) => _rankOf[id]!;
}

/// Makes the random decision for one round. Pure, so it is easy to test.
ChoiceResult decide(List<int> ids, GameSettings settings, Random random) {
  assert(ids.length >= settings.minFingers);
  final shuffled = List<int>.of(ids)..shuffle(random);
  return switch (settings.mode) {
    GameMode.chooser => WinnersResult(shuffled.take(settings.winners).toSet()),
    GameMode.teams => TeamsResult({
      for (var i = 0; i < shuffled.length; i++) shuffled[i]: i % settings.teams,
    }, settings.teams),
    GameMode.order => OrderResult(shuffled),
  };
}
