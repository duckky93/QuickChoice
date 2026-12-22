import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ad_controller.dart';
import '../ads/privacy_options.dart';
import '../game/game_controller.dart';
import '../game/game_settings.dart';
import 'finger_painter.dart';
import 'privacy_dialog.dart';
import 'settings_bar.dart';

/// The whole game: a full-screen multi-touch surface.
class ChooserScreen extends StatefulWidget {
  const ChooserScreen({
    super.key,
    this.controller,
    this.adController,
    this.privacyOptions,
  });

  /// Injected by tests; the screen makes its own otherwise.
  final GameController? controller;

  /// Runs ad breaks between rounds; no ads when null.
  final AdController? adController;

  /// Shows the privacy button; hidden when null.
  final PrivacyOptions? privacyOptions;

  @override
  State<ChooserScreen> createState() => _ChooserScreenState();
}

class _ChooserScreenState extends State<ChooserScreen>
    with SingleTickerProviderStateMixin {
  late final GameController _controller =
      widget.controller ?? GameController(onEvent: _haptic);
  late final Ticker _ticker = createTicker((_) {
    _controller.tick();
    if (!_controller.needsTicking) _ticker.stop();
  });

  static void _haptic(GameEvent event) {
    switch (event) {
      case GameEvent.fingerAdded:
        HapticFeedback.selectionClick();
      case GameEvent.fingerRemoved:
        break;
      case GameEvent.chosen:
        HapticFeedback.heavyImpact();
      case GameEvent.tooManyFingers:
        HapticFeedback.vibrate();
      case GameEvent.roundFinished:
        break;
    }
  }

  void _onGameEvent(GameEvent event) {
    if (event == GameEvent.roundFinished) widget.adController?.roundFinished();
  }

  @override
  void initState() {
    super.initState();
    _controller.addEventListener(_onGameEvent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // iPhones track at most 5 fingers: cap the settings to what is playable.
    final limit = touchLimitFor(
      isIOS: defaultTargetPlatform == TargetPlatform.iOS,
      shortestSide: MediaQuery.sizeOf(context).shortestSide,
    );
    final settings = _controller.settings;
    if (settings.touchLimit != limit) {
      _controller.settings = settings.withTouchLimit(limit);
    }
  }

  void _ensureTicking() {
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.removeEventListener(_onGameEvent);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) {
              _controller.pointerDown(e.pointer, e.localPosition);
              _ensureTicking();
            },
            onPointerMove: (e) =>
                _controller.pointerMove(e.pointer, e.localPosition),
            onPointerUp: (e) => _controller.pointerUp(e.pointer),
            onPointerCancel: (e) => _controller.pointerCancel(e.pointer),
            child: CustomPaint(
              painter: FingerPainter(_controller),
              size: Size.infinite,
            ),
          ),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _Overlay(
              controller: _controller,
              privacyOptions: widget.privacyOptions,
            ),
          ),
          if (widget.adController case final ads?)
            ListenableBuilder(
              listenable: ads,
              builder: (context, _) =>
                  ads.onBreak ? const _AdBreak() : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}

/// The settings bar and hint text, shown while nobody is touching.
class _Overlay extends StatelessWidget {
  const _Overlay({required this.controller, this.privacyOptions});

  final GameController controller;
  final PrivacyOptions? privacyOptions;

  @override
  Widget build(BuildContext context) {
    final idle =
        controller.phase == GamePhase.idle && controller.ghosts.isEmpty;
    final settings = controller.settings;
    final waitingForMore =
        controller.phase == GamePhase.waiting && !controller.hasEnoughFingers;

    final String? hint = controller.showTooManyFingers
        ? 'This phone can only track ${settings.touchLimit} fingers at once.\n'
              'Play with ${settings.touchLimit} people or fewer.'
        : idle
        ? _idleHint(settings)
        : waitingForMore
        ? 'Need at least ${settings.minFingers} fingers'
        : null;

    return Stack(
      children: [
        Center(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: hint == null ? 0 : 1,
              duration: const Duration(milliseconds: 250),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  hint ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: SafeArea(
            child: IgnorePointer(
              ignoring: !idle,
              child: AnimatedOpacity(
                opacity: idle ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: SettingsBar(
                  settings: settings,
                  onChanged: (value) => controller.settings = value,
                  onPrivacy: switch (privacyOptions) {
                    final options? => () => showDialog<void>(
                      context: context,
                      builder: (_) => PrivacyDialog(options: options),
                    ),
                    null => null,
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _idleHint(GameSettings settings) => switch (settings.mode) {
    GameMode.chooser =>
      settings.winners == 1
          ? 'Everyone put a finger on the screen.\nOne will be chosen.'
          : 'Everyone put a finger on the screen.\n'
                '${settings.winners} will be chosen.',
    GameMode.teams =>
      'Everyone put a finger on the screen.\n'
          'You will be split into ${settings.teams} teams.',
    GameMode.order =>
      'Everyone put a finger on the screen.\nYou will be put in order.',
  };
}

/// Covers the screen before an interstitial: announces the break and
/// swallows every touch, so the next round can't start under the ad.
class _AdBreak extends StatelessWidget {
  const _AdBreak();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        ModalBarrier(dismissible: false, color: Colors.black87),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              SizedBox(height: 16),
              Text(
                'Short ad break',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'The next round starts right after the ad.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
