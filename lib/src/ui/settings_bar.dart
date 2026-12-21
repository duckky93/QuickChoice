import 'package:material_ui/material_ui.dart';

import '../game/game_settings.dart';

/// Mode picker plus a +/- stepper for the number of winners or teams.
class SettingsBar extends StatelessWidget {
  const SettingsBar({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final GameSettings settings;
  final ValueChanged<GameSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final count = settings.count;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SegmentedButton<GameMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: GameMode.chooser,
                icon: Icon(Icons.emoji_events),
                label: Text('Choose'),
              ),
              ButtonSegment(
                value: GameMode.teams,
                icon: Icon(Icons.groups),
                label: Text('Teams'),
              ),
              ButtonSegment(
                value: GameMode.order,
                icon: Icon(Icons.format_list_numbered),
                label: Text('Order'),
              ),
            ],
            selected: {settings.mode},
            onSelectionChanged: (selection) =>
                onChanged(settings.copyWith(mode: selection.single)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: count == null
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Fewer',
                        onPressed: settings.canDecrement
                            ? () => onChanged(settings.withCountDelta(-1))
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      SizedBox(
                        width: 112,
                        child: Text(
                          settings.mode == GameMode.chooser
                              ? '$count ${count == 1 ? 'winner' : 'winners'}'
                              : '$count teams',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'More',
                        onPressed: settings.canIncrement
                            ? () => onChanged(settings.withCountDelta(1))
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
