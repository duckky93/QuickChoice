import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../ads/privacy_options.dart';
import '../game/palette.dart';
import '../settings/app_preferences.dart';
import 'privacy_dialog.dart';

/// Each language under its own name, so players can find theirs whatever
/// the app is currently set to.
const Map<String, String> languageNames = {
  'en': 'English (US)',
  'es': 'Español',
  'fr': 'Français',
  'hi': 'हिन्दी',
  'ja': '日本語',
  'ko': '한국어',
  'vi': 'Tiếng Việt',
  'zh': '简体中文',
};

/// Language, colors and privacy. Every change applies at once.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.preferences,
    this.privacyOptions,
  });

  final AppPreferences preferences;

  /// Adds the privacy entry; none when null.
  final PrivacyOptions? privacyOptions;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: preferences,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final background = preferences.background.color;
        return Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            backgroundColor: background,
            title: Text(l10n.settings),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.language),
                      title: Text(l10n.language),
                      subtitle: Text(
                        languageNames[preferences.language] ??
                            l10n.systemLanguage,
                      ),
                      onTap: () => _pickLanguage(context),
                    ),
                    _SectionTitle(l10n.fingerColors),
                    for (final palette in FingerPalette.values)
                      ListTile(
                        title: Text(_paletteName(l10n, palette)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final color in palette.colors)
                                _Swatch(color: color),
                            ],
                          ),
                        ),
                        selected: palette == preferences.palette,
                        trailing: _check(palette == preferences.palette),
                        onTap: () => preferences.palette = palette,
                      ),
                    _SectionTitle(l10n.background),
                    for (final option in BoardBackground.values)
                      ListTile(
                        leading: _Swatch(color: option.color, size: 32),
                        title: Text(_backgroundName(l10n, option)),
                        selected: option == preferences.background,
                        trailing: _check(option == preferences.background),
                        onTap: () => preferences.background = option,
                      ),
                    if (privacyOptions case final options?) ...[
                      const Divider(height: 32),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: Text(l10n.privacy),
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => PrivacyDialog(options: options),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget? _check(bool selected) =>
      selected ? const Icon(Icons.check) : null;

  Future<void> _pickLanguage(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.language),
        children: [
          for (final MapEntry(key: code, value: name) in <String?, String>{
            null: l10n.systemLanguage,
            ...languageNames,
          }.entries)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              title: Text(name),
              selected: code == preferences.language,
              trailing: _check(code == preferences.language),
              onTap: () {
                Navigator.of(context).pop();
                preferences.language = code;
              },
            ),
        ],
      ),
    );
  }

  static String _paletteName(AppLocalizations l10n, FingerPalette palette) =>
      switch (palette) {
        FingerPalette.neon => l10n.paletteNeon,
        FingerPalette.pastel => l10n.palettePastel,
        FingerPalette.jewel => l10n.paletteJewel,
        FingerPalette.colorBlind => l10n.paletteColorBlind,
      };

  static String _backgroundName(
    AppLocalizations l10n,
    BoardBackground background,
  ) => switch (background) {
    BoardBackground.black => l10n.backgroundBlack,
    BoardBackground.midnight => l10n.backgroundMidnight,
    BoardBackground.navy => l10n.backgroundNavy,
    BoardBackground.charcoal => l10n.backgroundCharcoal,
  };
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, this.size = 18});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white38),
      ),
    );
  }
}
