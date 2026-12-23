import 'dart:math';
import 'dart:ui' show Color, Offset;

import 'package:flutter/foundation.dart';

import 'choice.dart';
import 'game_settings.dart';
import 'palette.dart';

enum GamePhase {
  /// No fingers on the screen.
  idle,

  /// Fingers are down; once enough are down and none is added or lifted for
  /// [GameController.holdDuration], the round is decided.
  waiting,

  /// The result is shown until every finger is lifted.
  result,

  /// Every finger was lifted after the result; the screen fades out.
  finishing,
}

enum GameEvent {
  fingerAdded,
  fingerRemoved,
  chosen,
  tooManyFingers,

  /// Everyone lifted their fingers after a result: a natural break.
  roundFinished,
}

class Finger {
  Finger({
    required this.id,
    required this.position,
    required this.color,
    required this.addedAt,
  });

  final int id;
  Offset position;
  final Color color;
  final Duration addedAt;
}

/// A finger lifted during [GamePhase.waiting], kept briefly to animate out.
class GhostFinger {
  GhostFinger(this.finger, this.removedAt);

  final Finger finger;
  final Duration removedAt;
}

/// Tracks the fingers on the screen and runs a round.
///
/// Time comes from [clock] so the state machine can be driven by tests;
/// call [tick] every frame while [needsTicking] is true.
class GameController extends ChangeNotifier {
  GameController({
    Duration Function()? clock,
    Random? random,
    this.holdDuration = const Duration(milliseconds: 2500),
    this.ghostDuration = const Duration(milliseconds: 250),
    this.finishDuration = const Duration(milliseconds: 600),
    this.noticeDuration = const Duration(milliseconds: 3000),
    this.onEvent,
  }) : _clock = clock ?? _stopwatchClock(),
       _random = random ?? Random();

  static Duration Function() _stopwatchClock() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }

  final Duration Function() _clock;
  final Random _random;
  final Duration holdDuration;
  final Duration ghostDuration;
  final Duration finishDuration;

  /// How long the "too many fingers" notice stays up.
  final Duration noticeDuration;

  /// Cancels this close together count as one burst.
  static const Duration _cancelBurstWindow = Duration(milliseconds: 100);
  final void Function(GameEvent event)? onEvent;
  final List<void Function(GameEvent event)> _eventListeners = [];

  /// Also notifies [listener] of every [GameEvent], after [onEvent].
  void addEventListener(void Function(GameEvent event) listener) =>
      _eventListeners.add(listener);

  void removeEventListener(void Function(GameEvent event) listener) =>
      _eventListeners.remove(listener);

  void _emit(GameEvent event) {
    onEvent?.call(event);
    for (final listener in List.of(_eventListeners)) {
      listener(event);
    }
  }

  GameSettings _settings = const GameSettings();
  FingerPalette _palette = FingerPalette.neon;
  GamePhase _phase = GamePhase.idle;
  final Map<int, Finger> _fingers = {};
  final Set<int> _down = {};
  final List<GhostFinger> _ghosts = [];
  Duration _stableSince = Duration.zero;
  Duration _resultAt = Duration.zero;
  Duration _finishAt = Duration.zero;
  ChoiceResult? _result;
  Duration? _tooManyFingersAt;
  Duration _lastCancelAt = Duration.zero;
  int _cancelBurst = 0;

  Duration get now => _clock();
  GameSettings get settings => _settings;
  FingerPalette get palette => _palette;
  GamePhase get phase => _phase;

  /// Fingers taking part in the round, in the order they touched down.
  /// During [GamePhase.result] this includes fingers already lifted.
  Iterable<Finger> get fingers => _fingers.values;
  List<GhostFinger> get ghosts => List.unmodifiable(_ghosts);
  ChoiceResult? get result => _result;
  Duration get resultAt => _resultAt;
  Duration get finishAt => _finishAt;
  int get fingerCount => _fingers.length;
  bool get hasEnoughFingers => _fingers.length >= _settings.minFingers;

  /// 0 to 1: how far the countdown has run. 0 while too few fingers are down.
  double get countdownProgress {
    if (_phase != GamePhase.waiting || !hasEnoughFingers) return 0;
    final held = now - _stableSince;
    return (held.inMicroseconds / holdDuration.inMicroseconds).clamp(0.0, 1.0);
  }

  /// True for a while after the device dropped every touch because one
  /// finger too many was put down (see [GameSettings.touchLimit]).
  bool get showTooManyFingers {
    final at = _tooManyFingersAt;
    return at != null && now - at < noticeDuration;
  }

  bool get needsTicking =>
      _phase != GamePhase.idle || _ghosts.isNotEmpty || showTooManyFingers;

  set settings(GameSettings value) {
    if (value == _settings) return;
    _settings = value;
    // Changing the rule mid-countdown restarts it.
    _stableSince = now;
    notifyListeners();
  }

  /// Colors for fingers that touch down from now on, and for teams.
  set palette(FingerPalette value) {
    if (value == _palette) return;
    _palette = value;
    notifyListeners();
  }

  void pointerDown(int id, Offset position) {
    _tooManyFingersAt = null;
    if (_phase == GamePhase.finishing) _reset();
    if (_phase == GamePhase.result) return; // Latecomers don't join.
    final t = now;
    _fingers[id] = Finger(
      id: id,
      position: position,
      color: _nextColor(id),
      addedAt: t,
    );
    _down.add(id);
    _phase = GamePhase.waiting;
    _stableSince = t;
    _emit(GameEvent.fingerAdded);
    notifyListeners();
  }

  void pointerMove(int id, Offset position) {
    final finger = _fingers[id];
    if (finger == null || !_down.contains(id)) return;
    finger.position = position;
    notifyListeners();
  }

  /// The system took a touch away. On iPhone, putting down a finger beyond
  /// the touch limit cancels every touch at once: when exactly that many
  /// are cancelled together, [showTooManyFingers] turns on.
  void pointerCancel(int id) {
    if (!_down.contains(id)) return;
    final t = now;
    _cancelBurst = _cancelBurst > 0 && t - _lastCancelAt <= _cancelBurstWindow
        ? _cancelBurst + 1
        : 1;
    _lastCancelAt = t;
    pointerUp(id);
    final limit = _settings.touchLimit;
    if (limit != null && _down.isEmpty && _cancelBurst >= limit) {
      _tooManyFingersAt = t;
      _emit(GameEvent.tooManyFingers);
      notifyListeners();
    }
  }

  void pointerUp(int id) {
    if (!_down.remove(id)) return;
    final t = now;
    switch (_phase) {
      case GamePhase.waiting:
        final finger = _fingers.remove(id)!;
        _ghosts.add(GhostFinger(finger, t));
        _stableSince = t;
        if (_fingers.isEmpty) _phase = GamePhase.idle;
        _emit(GameEvent.fingerRemoved);
      case GamePhase.result:
        // Keep showing the lifted finger's result until everyone lets go.
        if (_down.isEmpty) {
          _phase = GamePhase.finishing;
          _finishAt = t;
          _emit(GameEvent.roundFinished);
        }
      case GamePhase.idle:
      case GamePhase.finishing:
        break;
    }
    notifyListeners();
  }

  /// Advances timers. Call once per frame while [needsTicking].
  void tick() {
    final t = now;
    _ghosts.removeWhere((g) => t - g.removedAt >= ghostDuration);
    switch (_phase) {
      case GamePhase.waiting:
        if (hasEnoughFingers && t - _stableSince >= holdDuration) {
          _result = decide(_fingers.keys.toList(), _settings, _random);
          _resultAt = t;
          _phase = GamePhase.result;
          _emit(GameEvent.chosen);
        }
      case GamePhase.finishing:
        if (t - _finishAt >= finishDuration) _reset();
      case GamePhase.idle:
      case GamePhase.result:
        break;
    }
    notifyListeners();
  }

  void _reset() {
    _fingers.clear();
    _down.clear();
    _ghosts.clear();
    _result = null;
    _phase = GamePhase.idle;
  }

  Color _nextColor(int id) {
    final used = {for (final f in _fingers.values) f.color};
    final colors = _palette.colors;
    for (final color in colors) {
      if (!used.contains(color)) return color;
    }
    return colors[id % colors.length];
  }
}
