import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../game/game_settings.dart';

/// Mode picker plus a +/- stepper for the number of winners or teams.
class SettingsBar extends StatelessWidget {
  const SettingsBar({
    super.key,
    required this.settings,
    required this.onChanged,
    required this.onOpenSettings,
  });

  final GameSettings settings;
  final ValueChanged<GameSettings> onChanged;

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = settings.count;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Shrinks on narrow screens instead of breaking words.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: SegmentedButton<GameMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: GameMode.chooser,
                  icon: const Icon(Icons.emoji_events),
                  label: Text(l10n.modeChoose),
                ),
                ButtonSegment(
                  value: GameMode.teams,
                  icon: const Icon(Icons.groups),
                  label: Text(l10n.modeTeams),
                ),
                ButtonSegment(
                  value: GameMode.order,
                  icon: const Icon(Icons.format_list_numbered),
                  label: Text(l10n.modeOrder),
                ),
              ],
              selected: {settings.mode},
              onSelectionChanged: (selection) =>
                  onChanged(settings.copyWith(mode: selection.single)),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            // The settings button shares this row, so it takes no extra space
            // from the play area.
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (count != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.fewer,
                        onPressed: settings.canDecrement
                            ? () => onChanged(settings.withCountDelta(-1))
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      SizedBox(
                        width: 112,
                        // Shrinks long translations instead of wrapping them.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            settings.mode == GameMode.chooser
                                ? l10n.winners(count)
                                : l10n.teams(count),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.more,
                        onPressed: settings.canIncrement
                            ? () => onChanged(settings.withCountDelta(1))
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: l10n.settings,
                    onPressed: onOpenSettings,
                    icon: const Icon(Icons.settings),
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
