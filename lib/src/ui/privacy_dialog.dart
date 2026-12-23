import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../ads/privacy_options.dart';

/// The in-app privacy text Google Play asks for, plus the way back to the
/// ad consent form where the law requires one.
class PrivacyDialog extends StatelessWidget {
  const PrivacyDialog({super.key, required this.options});

  final PrivacyOptions options;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: options,
      builder: (context, _) => AlertDialog(
        title: Text(l10n.privacy),
        content: SingleChildScrollView(child: SelectableText(l10n.privacyBody)),
        actions: [
          if (options.isRequired)
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                options.show();
              },
              child: Text(l10n.adPrivacyChoices),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}
