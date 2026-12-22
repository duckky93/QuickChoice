import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'src/ads/ad_config.dart';
import 'src/ads/ad_controller.dart';
import 'src/ads/ad_policy.dart';
import 'src/ads/admob_interstitials.dart';
import 'src/ui/chooser_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Full screen: the whole display is the play area.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  AdController? adController;
  final platform = defaultTargetPlatform;
  if (!kIsWeb &&
      (platform == TargetPlatform.android || platform == TargetPlatform.iOS)) {
    final ads = AdMobInterstitials(adUnitId: interstitialAdUnitId(platform));
    // Consent (its form needs a visible app) and the first ad load in the
    // background, after the first frame; the game is playable at once.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(ads.start()));
    adController = AdController(ads: ads, policy: AdPolicy());
  }

  runApp(QuickChoiceApp(adController: adController));
}

class QuickChoiceApp extends StatelessWidget {
  const QuickChoiceApp({super.key, this.adController});

  /// Ad breaks between rounds; none when null (tests, other platforms).
  final AdController? adController;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
      home: ChooserScreen(adController: adController),
    );
  }
}
