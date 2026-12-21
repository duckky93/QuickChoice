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
  }) : assert(winners >= minWinners && winners <= maxWinners),
       assert(teams >= minTeams && teams <= maxTeams);

  static const int minWinners = 1;
  static const int maxWinners = 5;
  static const int minTeams = 2;
  static const int maxTeams = 5;

  final GameMode mode;
  final int winners;
  final int teams;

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
    GameMode.chooser => winners < maxWinners,
    GameMode.teams => teams < maxTeams,
    GameMode.order => false,
  };

  bool get canDecrement => switch (mode) {
    GameMode.chooser => winners > minWinners,
    GameMode.teams => teams > minTeams,
    GameMode.order => false,
  };

  GameSettings withCountDelta(int delta) => switch (mode) {
    GameMode.chooser => copyWith(
      winners: (winners + delta).clamp(minWinners, maxWinners),
    ),
    GameMode.teams => copyWith(
      teams: (teams + delta).clamp(minTeams, maxTeams),
    ),
    GameMode.order => this,
  };

  GameSettings copyWith({GameMode? mode, int? winners, int? teams}) =>
      GameSettings(
        mode: mode ?? this.mode,
        winners: winners ?? this.winners,
        teams: teams ?? this.teams,
      );

  @override
  bool operator ==(Object other) =>
      other is GameSettings &&
      other.mode == mode &&
      other.winners == winners &&
      other.teams == teams;

  @override
  int get hashCode => Object.hash(mode, winners, teams);
}
