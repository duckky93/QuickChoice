import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'src/ads/ad_config.dart';
import 'src/ads/ad_controller.dart';
import 'src/ads/admob_interstitials.dart';
import 'src/ads/privacy_options.dart';
import 'src/settings/app_preferences.dart';
import 'src/ui/chooser_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Full screen: the whole display is the play area.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final preferences = await AppPreferences.load();

  AdController? adController;
  PrivacyOptions? privacyOptions;
  final platform = defaultTargetPlatform;
  if (!kIsWeb &&
      (platform == TargetPlatform.android || platform == TargetPlatform.iOS)) {
    late final PrivacyOptions privacy;
    final ads = AdMobInterstitials(
      adUnitId: interstitialAdUnitId(platform),
      onConsentUpdated: () => privacy.refresh(),
    );
    privacy = PrivacyOptions(onChanged: ads.consentChanged);
    privacyOptions = privacy;
    // Consent (its form needs a visible app) and the first ad load in the
    // background, after the first frame; the game is playable at once.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(ads.start()));
    adController = AdController(ads: ads, policy: createAdPolicy());
  }

  runApp(
    QuickChoiceApp(
      preferences: preferences,
      adController: adController,
      privacyOptions: privacyOptions,
    ),
  );
}

class QuickChoiceApp extends StatelessWidget {
  const QuickChoiceApp({
    super.key,
    required this.preferences,
    this.adController,
    this.privacyOptions,
  });

  final AppPreferences preferences;

  /// Ad breaks between rounds; none when null (tests, other platforms).
  final AdController? adController;

  /// Adds the privacy entry to the settings; none when null.
  final PrivacyOptions? privacyOptions;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: preferences,
      builder: (context, _) => MaterialApp(
        locale: preferences.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        title: 'QuickChoice',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2EC4FF),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: Colors.black,
        ),
        home: ChooserScreen(
          preferences: preferences,
          adController: adController,
          privacyOptions: privacyOptions,
        ),
      ),
    );
  }
}
