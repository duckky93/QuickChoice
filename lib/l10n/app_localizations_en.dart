// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get modeChoose => 'Choose';

  @override
  String get modeTeams => 'Teams';

  @override
  String get modeOrder => 'Order';

  @override
  String winners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count winners',
      one: '1 winner',
    );
    return '$_temp0';
  }

  @override
  String teams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teams',
    );
    return '$_temp0';
  }

  @override
  String get fewer => 'Fewer';

  @override
  String get more => 'More';

  @override
  String get settings => 'Settings';

  @override
  String hintChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Everyone put a finger on the screen.\n$count will be chosen.',
      one: 'Everyone put a finger on the screen.\nOne will be chosen.',
    );
    return '$_temp0';
  }

  @override
  String hintTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Everyone put a finger on the screen.\nYou will be split into $count teams.',
    );
    return '$_temp0';
  }

  @override
  String get hintOrder =>
      'Everyone put a finger on the screen.\nYou will be put in order.';

  @override
  String hintMoreFingers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Need at least $count fingers',
    );
    return '$_temp0';
  }

  @override
  String hintTouchLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'This phone can only track $count fingers at once.\nPlay with $count people or fewer.',
    );
    return '$_temp0';
  }

  @override
  String get adBreakTitle => 'Short ad break';

  @override
  String get adBreakBody => 'The next round starts right after the ad.';

  @override
  String get close => 'Close';

  @override
  String get language => 'Language';

  @override
  String get systemLanguage => 'Same as device';

  @override
  String get fingerColors => 'Finger colors';

  @override
  String get paletteNeon => 'Neon';

  @override
  String get palettePastel => 'Pastel';

  @override
  String get paletteJewel => 'Jewel';

  @override
  String get paletteColorBlind => 'Color-blind friendly';

  @override
  String get background => 'Background';

  @override
  String get backgroundBlack => 'Black';

  @override
  String get backgroundMidnight => 'Midnight purple';

  @override
  String get backgroundNavy => 'Navy';

  @override
  String get backgroundCharcoal => 'Charcoal';

  @override
  String get privacy => 'Privacy';

  @override
  String get adPrivacyChoices => 'Ad privacy choices';

  @override
  String get privacyBody =>
      'QuickChoice has no accounts, and its developer does not collect or store any data about you. Your touches and settings stay on this device.\n\nAds are provided by Google AdMob. To show and measure ads and prevent fraud, Google may collect your IP address (which can show your approximate location), device and advertising identifiers, how you interact with ads, and diagnostic information.\n\nHow Google uses this data:\npolicies.google.com/technologies/partner-sites\n\nYou can reset or delete your advertising ID in your device settings. Questions? Use the developer contact on the app\'s store page.';
}
