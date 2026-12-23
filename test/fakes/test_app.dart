import 'package:material_ui/material_ui.dart';
import 'package:quick_choice/l10n/app_localizations.dart';
import 'package:quick_choice/src/ads/ad_controller.dart';
import 'package:quick_choice/src/game/game_controller.dart';
import 'package:quick_choice/src/settings/app_preferences.dart';
import 'package:quick_choice/src/ui/chooser_screen.dart';

/// The game screen in English, driven by the test's own [controller].
Widget gameScreen(GameController controller, {AdController? adController}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChooserScreen(
        preferences: AppPreferences(),
        controller: controller,
        adController: adController,
      ),
    );
