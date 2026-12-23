import 'dart:ui' show Color;

/// A set of finger colors the player can pick in the settings.
///
/// Colors are handed to fingers as they touch down, in order. The first
/// [teamCount] double as the team colors, so they are the easiest to tell
/// apart.
enum FingerPalette {
  neon([
    Color(0xFFFF3B6B), // pink red
    Color(0xFF2EC4FF), // sky blue
    Color(0xFFFFC233), // amber
    Color(0xFF4BE37A), // green
    Color(0xFFB45CFF), // violet
    Color(0xFFFF8A3D), // orange
    Color(0xFF27E0C8), // teal
    Color(0xFFFF5CE1), // magenta
    Color(0xFF8FA6FF), // periwinkle
    Color(0xFFE8F05A), // lime
  ]),
  pastel([
    Color(0xFFFF9AA8),
    Color(0xFF8FD3FF),
    Color(0xFFFFE08A),
    Color(0xFF9BE8A8),
    Color(0xFFC9A7FF),
    Color(0xFFFFBE94),
    Color(0xFF8CEBDD),
    Color(0xFFFFA9E6),
    Color(0xFFA9B8FF),
    Color(0xFFE3F0A0),
  ]),
  jewel([
    Color(0xFFE5405E),
    Color(0xFF3F8CFF),
    Color(0xFFF0A81E),
    Color(0xFF2FB56A),
    Color(0xFF9A5CF0),
    Color(0xFFF06A2B),
    Color(0xFF1FB0B0),
    Color(0xFFD94FB8),
    Color(0xFF9DB4D8),
    Color(0xFFC9C23A),
  ]),

  /// Searched for the largest difference between any two colors under
  /// normal vision and simulated protanopia, deuteranopia and tritanopia.
  colorBlind([
    Color(0xFFDDFF00),
    Color(0xFF997733),
    Color(0xFFBB33FF),
    Color(0xFFFF00BB),
    Color(0xFF99FFBB),
    Color(0xFFDD9900),
    Color(0xFFFFDDFF),
    Color(0xFF00BBFF),
    Color(0xFFBBFF77),
    Color(0xFF559977),
  ]);

  const FingerPalette(this.colors);

  static const int teamCount = 5;

  final List<Color> colors;

  Color teamColor(int team) => colors[team];
}

/// The color behind the fingers. All dark, so that every [FingerPalette]
/// and the white text stay readable on it.
enum BoardBackground {
  black(Color(0xFF000000)),
  midnight(Color(0xFF12092B)),
  navy(Color(0xFF071A2E)),
  charcoal(Color(0xFF1C1C1E));

  const BoardBackground(this.color);

  final Color color;
}
