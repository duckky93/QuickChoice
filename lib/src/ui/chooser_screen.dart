import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../ads/ad_controller.dart';
import '../ads/privacy_options.dart';
import '../game/game_controller.dart';
import '../game/game_settings.dart';
import '../settings/app_preferences.dart';
import 'finger_painter.dart';
import 'settings_bar.dart';
import 'settings_screen.dart';

/// The whole game: a full-screen multi-touch surface.
class ChooserScreen extends StatefulWidget {
  const ChooserScreen({
    super.key,
    required this.preferences,
    this.controller,
    this.adController,
    this.privacyOptions,
  });

  /// Colors to play with; the settings screen edits them.
  final AppPreferences preferences;

  /// Injected by tests; the screen makes its own otherwise.
  final GameController? controller;

  /// Runs ad breaks between rounds; no ads when null.
  final AdController? adController;

  /// Adds the privacy entry to the settings; none when null.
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
    widget.preferences.addListener(_applyPreferences);
    _applyPreferences();
  }

  @override
  void didUpdateWidget(ChooserScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.preferences == widget.preferences) return;
    oldWidget.preferences.removeListener(_applyPreferences);
    widget.preferences.addListener(_applyPreferences);
    _applyPreferences();
  }

  void _applyPreferences() => _controller.palette = widget.preferences.palette;

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          preferences: widget.preferences,
          privacyOptions: widget.privacyOptions,
        ),
      ),
    );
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
    widget.preferences.removeListener(_applyPreferences);
    _controller.removeEventListener(_onGameEvent);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.preferences,
      builder: (context, _) =>
          _buildBoard(context, widget.preferences.background.color),
    );
  }

  Widget _buildBoard(BuildContext context, Color background) {
    return Scaffold(
      backgroundColor: background,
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
              painter: FingerPainter(_controller, background: background),
              size: Size.infinite,
            ),
          ),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _Overlay(
              controller: _controller,
              onOpenSettings: _openSettings,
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
  const _Overlay({required this.controller, required this.onOpenSettings});

  final GameController controller;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final idle =
        controller.phase == GamePhase.idle && controller.ghosts.isEmpty;
    final settings = controller.settings;
    final waitingForMore =
        controller.phase == GamePhase.waiting && !controller.hasEnoughFingers;

    final String? hint = controller.showTooManyFingers
        ? l10n.hintTouchLimit(settings.touchLimit!)
        : idle
        ? _idleHint(l10n, settings)
        : waitingForMore
        ? l10n.hintMoreFingers(settings.minFingers)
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
                  onOpenSettings: onOpenSettings,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _idleHint(AppLocalizations l10n, GameSettings settings) =>
      switch (settings.mode) {
        GameMode.chooser => l10n.hintChoose(settings.winners),
        GameMode.teams => l10n.hintTeams(settings.teams),
        GameMode.order => l10n.hintOrder,
      };
}

/// Covers the screen before an interstitial: announces the break and
/// swallows every touch, so the next round can't start under the ad.
class _AdBreak extends StatelessWidget {
  const _AdBreak();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const ModalBarrier(dismissible: false, color: Colors.black87),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.adBreakTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.adBreakBody,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
