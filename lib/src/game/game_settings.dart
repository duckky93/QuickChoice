import 'dart:math';

/// What the app decides once everyone's fingers are on the screen.
enum GameMode {
  /// Picks [GameSettings.winners] fingers at random.
  chooser,

  /// Splits the fingers into [GameSettings.teams] balanced teams.
  teams,

  /// Gives every finger a random rank, 1 to n.
  order,
}

class GameSettings {
  const GameSettings({
    this.mode = GameMode.chooser,
    this.winners = 1,
    this.teams = 2,
    this.touchLimit,
  }) : assert(winners >= minWinners && winners <= maxWinners),
       assert(teams >= minTeams && teams <= maxTeams),
       assert(touchLimit == null || touchLimit >= minTeams + 1);

  static const int minWinners = 1;
  static const int maxWinners = 5;
  static const int minTeams = 2;
  static const int maxTeams = 5;

  final GameMode mode;
  final int winners;
  final int teams;

  /// Most fingers the device can track at once, or null if it is not a
  /// constraint (iPhone: 5; iPad and most Android phones: 10 or more).
  final int? touchLimit;

  /// Highest winner count playable on this device: there must be at least
  /// one loser, so it needs winners + 1 fingers.
  int get winnersCap =>
      touchLimit == null ? maxWinners : min(maxWinners, touchLimit! - 1);

  /// Highest team count playable on this device.
  int get teamsCap =>
      touchLimit == null ? maxTeams : min(maxTeams, touchLimit!);

  /// How many fingers must be down before the countdown starts.
  int get minFingers => switch (mode) {
    GameMode.chooser => winners + 1,
    GameMode.teams => teams,
    GameMode.order => 2,
  };

  /// The number the +/- stepper edits for this mode, or null if it has none.
  int? get count => switch (mode) {
    GameMode.chooser => winners,
    GameMode.teams => teams,
    GameMode.order => null,
  };

  bool get canIncrement => switch (mode) {
    GameMode.chooser => winners < winnersCap,
    GameMode.teams => teams < teamsCap,
    GameMode.order => false,
  };

  bool get canDecrement => switch (mode) {
    GameMode.chooser => winners > minWinners,
    GameMode.teams => teams > minTeams,
    GameMode.order => false,
  };

  GameSettings withCountDelta(int delta) => switch (mode) {
    GameMode.chooser => copyWith(
      winners: (winners + delta).clamp(minWinners, winnersCap),
    ),
    GameMode.teams => copyWith(
      teams: (teams + delta).clamp(minTeams, teamsCap),
    ),
    GameMode.order => this,
  };

  /// These settings on a device that tracks at most [limit] fingers, with
  /// the counts lowered to what it can play.
  GameSettings withTouchLimit(int? limit) {
    final limited = GameSettings(
      mode: mode,
      winners: winners,
      teams: teams,
      touchLimit: limit,
    );
    return limited.copyWith(
      winners: min(winners, limited.winnersCap),
      teams: min(teams, limited.teamsCap),
    );
  }

  GameSettings copyWith({GameMode? mode, int? winners, int? teams}) =>
      GameSettings(
        mode: mode ?? this.mode,
        winners: winners ?? this.winners,
        teams: teams ?? this.teams,
        touchLimit: touchLimit,
      );

  @override
  bool operator ==(Object other) =>
      other is GameSettings &&
      other.mode == mode &&
      other.winners == winners &&
      other.teams == teams &&
      other.touchLimit == touchLimit;

  @override
  int get hashCode => Object.hash(mode, winners, teams, touchLimit);
}

/// The most fingers a device can track at once, if that limits the game.
///
/// iPhones track at most 5 touches, and a 6th cancels all of them. iPads
/// track 11 and Android phones usually 10, which never limits the settings.
int? touchLimitFor({required bool isIOS, required double shortestSide}) =>
    isIOS && shortestSide < 600 ? 5 : null;
