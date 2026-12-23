import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/src/game/game_controller.dart';
import 'package:quick_choice/src/game/palette.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return max(x, y) / min(x, y);
}

void main() {
  for (final palette in FingerPalette.values) {
    test('${palette.name}: ten different colors, readable everywhere', () {
      expect(palette.colors.toSet(), hasLength(10));
      for (final color in palette.colors) {
        for (final background in BoardBackground.values) {
          expect(_contrast(color, background.color), greaterThan(4));
        }
        // Team and rank numbers are black on the finger's color.
        expect(_contrast(color, const Color(0xFF000000)), greaterThan(4.5));
      }
    });
  }

  test('fingers take their colors from the chosen palette', () {
    final controller = GameController()..palette = FingerPalette.pastel;
    for (var i = 0; i < 10; i++) {
      controller.pointerDown(i, Offset(i * 10, 0));
    }
    expect(controller.fingers.map((f) => f.color), FingerPalette.pastel.colors);
  });
}
