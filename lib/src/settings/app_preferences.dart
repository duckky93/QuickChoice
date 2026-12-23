import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../game/palette.dart';

/// The player's choices from the settings screen, kept between launches.
class AppPreferences extends ChangeNotifier {
  /// Without [store], choices last until the app closes.
  AppPreferences({SharedPreferences? store}) : _store = store {
    final language = store?.getString(_languageKey);
    if (_isSupported(language)) _language = language;
    _palette = _byName(FingerPalette.values, store?.getString(_paletteKey));
    _background = _byName(
      BoardBackground.values,
      store?.getString(_backgroundKey),
    );
  }

  /// Loads the saved choices, or the defaults if they can't be read.
  static Future<AppPreferences> load() async {
    try {
      return AppPreferences(store: await SharedPreferences.getInstance());
    } catch (error) {
      debugPrint('Settings could not be loaded: $error');
      return AppPreferences();
    }
  }

  static const _languageKey = 'language';
  static const _paletteKey = 'palette';
  static const _backgroundKey = 'background';

  final SharedPreferences? _store;
  String? _language;
  late FingerPalette _palette;
  late BoardBackground _background;

  /// Language code of [AppLocalizations.supportedLocales], or null to
  /// follow the device.
  String? get language => _language;
  set language(String? value) {
    if (value == _language || (value != null && !_isSupported(value))) return;
    _language = value;
    _save(_languageKey, value);
  }

  /// For `MaterialApp.locale`.
  Locale? get locale => switch (_language) {
    final code? => Locale(code),
    null => null,
  };

  FingerPalette get palette => _palette;
  set palette(FingerPalette value) {
    if (value == _palette) return;
    _palette = value;
    _save(_paletteKey, value.name);
  }

  BoardBackground get background => _background;
  set background(BoardBackground value) {
    if (value == _background) return;
    _background = value;
    _save(_backgroundKey, value.name);
  }

  Future<void> _save(String key, String? value) async {
    notifyListeners();
    try {
      await (value == null
          ? _store?.remove(key)
          : _store?.setString(key, value));
    } catch (error) {
      debugPrint('Setting $key could not be saved: $error');
    }
  }

  static bool _isSupported(String? code) => AppLocalizations.supportedLocales
      .any((locale) => locale.languageCode == code);

  /// The first value is the default.
  static T _byName<T extends Enum>(List<T> values, String? name) =>
      values.where((value) => value.name == name).firstOrNull ?? values.first;
}
