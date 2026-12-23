import 'dart:math';
import 'dart:ui';

import 'package:flutter/animation.dart' show Curves;
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart' show CustomPainter;

import '../game/choice.dart';
import '../game/game_controller.dart';

const double _baseRadius = 44;
const double _winnerRadius = 64;
const Duration _appearDuration = Duration(milliseconds: 260);
const Duration _revealDuration = Duration(milliseconds: 700);
const Duration _orderStagger = Duration(milliseconds: 180);

double _progress(Duration elapsed, Duration total) =>
    (elapsed.inMicroseconds / total.inMicroseconds).clamp(0.0, 1.0);

/// Draws every finger, the countdown rings and the result, straight from
/// the [GameController] state. Repaints whenever the controller notifies.
class FingerPainter extends CustomPainter {
  FingerPainter(this.controller, {required this.background})
    : super(repaint: controller);

  final GameController controller;

  /// The screen's color, shown in the spotlight around a single winner.
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final c = controller;
    final now = c.now;
    final seconds = now.inMicroseconds / Duration.microsecondsPerSecond;
    final pulse = sin(seconds * 2 * pi * 1.3) * 4;
    final reveal = Curves.easeOutCubic.transform(
      _progress(now - c.resultAt, _revealDuration),
    );
    final showResult =
        c.phase == GamePhase.result || c.phase == GamePhase.finishing;
    final opacity = c.phase == GamePhase.finishing
        ? 1 - _progress(now - c.finishAt, c.finishDuration)
        : 1.0;

    final result = c.result;
    if (showResult && result is WinnersResult && result.winners.length == 1) {
      _paintFlood(canvas, size, c, result.winners.single, reveal, opacity);
    }

    for (final ghost in c.ghosts) {
      final t = _progress(now - ghost.removedAt, c.ghostDuration);
      final f = ghost.finger;
      _paintFinger(
        canvas,
        f.position,
        (_baseRadius + pulse) * (1 - t),
        f.color,
        opacity: 1 - t,
      );
    }

    final countdown = c.countdownProgress;
    for (final f in c.fingers) {
      final appear = Curves.easeOutBack.transform(
        _progress(now - f.addedAt, _appearDuration),
      );
      final radius = (_baseRadius + pulse) * appear;

      if (!showResult) {
        _paintFinger(canvas, f.position, radius, f.color);
        if (countdown > 0) {
          _paintCountdown(canvas, f.position, radius, f.color, countdown);
        }
        continue;
      }

      switch (result!) {
        case WinnersResult(:final winners):
          if (winners.contains(f.id)) {
            final r = lerpDouble(_baseRadius, _winnerRadius, reveal)! + pulse;
            _paintFinger(canvas, f.position, r, f.color, opacity: opacity);
          } else {
            _paintFinger(
              canvas,
              f.position,
              radius * (1 - reveal * 0.5),
              f.color,
              opacity: (1 - reveal) * opacity,
            );
          }
        case TeamsResult(:final teamOf):
          final team = teamOf[f.id]!;
          final color = Color.lerp(f.color, c.palette.teamColor(team), reveal)!;
          _paintFinger(canvas, f.position, radius, color, opacity: opacity);
          _paintLabel(
            canvas,
            f.position,
            '${team + 1}',
            radius,
            opacity: reveal * opacity,
          );
        case final OrderResult order:
          final rank = order.rankOf(f.id);
          final t = Curves.easeOutBack.transform(
            _progress(
              now - c.resultAt - _orderStagger * (rank - 1),
              _revealDuration,
            ),
          );
          _paintFinger(canvas, f.position, radius, f.color, opacity: opacity);
          _paintLabel(
            canvas,
            f.position,
            '$rank',
            radius * t.clamp(0.0, 2.0),
            opacity: t.clamp(0.0, 1.0) * opacity,
          );
      }
    }
  }

  /// The winner's color washes over the screen from their finger, leaving a
  /// dark spotlight around it.
  void _paintFlood(
    Canvas canvas,
    Size size,
    GameController c,
    int winnerId,
    double reveal,
    double opacity,
  ) {
    final winner = c.fingers.where((f) => f.id == winnerId).firstOrNull;
    if (winner == null) return;
    final diagonal = size.longestSide * 1.5;
    canvas.drawCircle(
      winner.position,
      diagonal * reveal,
      Paint()..color = winner.color.withValues(alpha: 0.92 * opacity),
    );
    canvas.drawCircle(
      winner.position,
      (_winnerRadius + 26) * reveal,
      Paint()..color = background.withValues(alpha: opacity),
    );
  }

  void _paintFinger(
    Canvas canvas,
    Offset center,
    double radius,
    Color color, {
    double opacity = 1,
  }) {
    if (radius <= 0 || opacity <= 0) return;
    final paintColor = color.withValues(alpha: color.a * opacity);
    canvas.drawCircle(center, radius * 0.68, Paint()..color = paintColor);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = paintColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.14,
    );
  }

  void _paintCountdown(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double progress,
  ) {
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 14),
      -pi / 2,
      2 * pi * progress,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 5,
    );
  }

  void _paintLabel(
    Canvas canvas,
    Offset center,
    String text,
    double radius, {
    double opacity = 1,
  }) {
    if (radius <= 0 || opacity <= 0) return;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: const Color(0xFF000000).withValues(alpha: 0.85 * opacity),
          fontSize: radius * 0.8,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(FingerPainter oldDelegate) =>
      oldDelegate.controller != controller ||
      oldDelegate.background != background;
}
