import 'package:material_ui/material_ui.dart';

import '../ads/privacy_options.dart';

/// The in-app privacy text Google Play asks for, plus the way back to the
/// ad consent form where the law requires one.
class PrivacyDialog extends StatelessWidget {
  const PrivacyDialog({super.key, required this.options});

  final PrivacyOptions options;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: options,
      builder: (context, _) => AlertDialog(
        title: const Text('Privacy'),
        content: const SingleChildScrollView(
          child: SelectableText(
            'QuickChoice has no accounts, and its developer does not collect '
            'or store any data about you. Your touches are only used on this '
            'device to play the game.\n\n'
            'Ads are provided by Google AdMob. To show and measure ads and '
            'prevent fraud, Google may collect your IP address (which can '
            'show your approximate location), device and advertising '
            'identifiers, how you interact with ads, and diagnostic '
            'information.\n\n'
            'How Google uses this data:\n'
            'policies.google.com/technologies/partner-sites\n\n'
            'You can reset or delete your advertising ID in your device '
            'settings. Questions? Use the developer contact on the app\'s '
            'store page.',
          ),
        ),
        actions: [
          if (options.isRequired)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                options.show();
              },
              child: const Text('Ad privacy choices'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
