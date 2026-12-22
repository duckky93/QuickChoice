import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Lets players change their ad consent later, which the consent rules
/// (GDPR and similar) require wherever consent was asked for.
class PrivacyOptions extends ChangeNotifier {
  /// [checkRequired] and [showForm] stand in for the ad SDK in tests.
  PrivacyOptions({
    required this.onChanged,
    Future<bool> Function()? checkRequired,
    Future<void> Function()? showForm,
  }) : _checkRequired = checkRequired ?? _umpRequired,
       _showForm = showForm ?? _umpForm;

  /// Called after the player closed the consent form.
  final VoidCallback onChanged;
  final Future<bool> Function() _checkRequired;
  final Future<void> Function() _showForm;

  bool _required = false;

  /// True where players must be able to reopen the consent form.
  bool get isRequired => _required;

  /// Call when consent information has been updated.
  Future<void> refresh() async {
    try {
      final required = await _checkRequired();
      if (required == _required) return;
      _required = required;
      notifyListeners();
    } catch (error) {
      debugPrint('[ads] privacy options check failed: $error');
    }
  }

  /// Opens the consent form.
  Future<void> show() async {
    try {
      await _showForm();
    } catch (error) {
      debugPrint('[ads] privacy options form failed: $error');
    }
    onChanged();
  }

  static Future<bool> _umpRequired() async =>
      await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
      PrivacyOptionsRequirementStatus.required;

  static Future<void> _umpForm() => ConsentForm.showPrivacyOptionsForm((error) {
    if (error != null) debugPrint('[ads] privacy form: ${error.message}');
  });
}
