import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('ja'),
    Locale('ko'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// No description provided for @modeChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get modeChoose;

  /// No description provided for @modeTeams.
  ///
  /// In en, this message translates to:
  /// **'Teams'**
  String get modeTeams;

  /// No description provided for @modeOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get modeOrder;

  /// No description provided for @winners.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 winner} other{{count} winners}}'**
  String winners(int count);

  /// No description provided for @teams.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} teams}}'**
  String teams(int count);

  /// No description provided for @fewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer'**
  String get fewer;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @hintChoose.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Everyone put a finger on the screen.\nOne will be chosen.} other{Everyone put a finger on the screen.\n{count} will be chosen.}}'**
  String hintChoose(int count);

  /// No description provided for @hintTeams.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Everyone put a finger on the screen.\nYou will be split into {count} teams.}}'**
  String hintTeams(int count);

  /// No description provided for @hintOrder.
  ///
  /// In en, this message translates to:
  /// **'Everyone put a finger on the screen.\nYou will be put in order.'**
  String get hintOrder;

  /// No description provided for @hintMoreFingers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Need at least {count} fingers}}'**
  String hintMoreFingers(int count);

  /// No description provided for @hintTouchLimit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{This phone can only track {count} fingers at once.\nPlay with {count} people or fewer.}}'**
  String hintTouchLimit(int count);

  /// No description provided for @adBreakTitle.
  ///
  /// In en, this message translates to:
  /// **'Short ad break'**
  String get adBreakTitle;

  /// No description provided for @adBreakBody.
  ///
  /// In en, this message translates to:
  /// **'The next round starts right after the ad.'**
  String get adBreakBody;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemLanguage.
  ///
  /// In en, this message translates to:
  /// **'Same as device'**
  String get systemLanguage;

  /// No description provided for @fingerColors.
  ///
  /// In en, this message translates to:
  /// **'Finger colors'**
  String get fingerColors;

  /// No description provided for @paletteNeon.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get paletteNeon;

  /// No description provided for @palettePastel.
  ///
  /// In en, this message translates to:
  /// **'Pastel'**
  String get palettePastel;

  /// No description provided for @paletteJewel.
  ///
  /// In en, this message translates to:
  /// **'Jewel'**
  String get paletteJewel;

  /// No description provided for @paletteColorBlind.
  ///
  /// In en, this message translates to:
  /// **'Color-blind friendly'**
  String get paletteColorBlind;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @backgroundBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get backgroundBlack;

  /// No description provided for @backgroundMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight purple'**
  String get backgroundMidnight;

  /// No description provided for @backgroundNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get backgroundNavy;

  /// No description provided for @backgroundCharcoal.
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get backgroundCharcoal;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @adPrivacyChoices.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adPrivacyChoices;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'QuickChoice has no accounts, and its developer does not collect or store any data about you. Your touches and settings stay on this device.\n\nAds are provided by Google AdMob. To show and measure ads and prevent fraud, Google may collect your IP address (which can show your approximate location), device and advertising identifiers, how you interact with ads, and diagnostic information.\n\nHow Google uses this data:\npolicies.google.com/technologies/partner-sites\n\nYou can reset or delete your advertising ID in your device settings. Questions? Use the developer contact on the app\'s store page.'**
  String get privacyBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'es',
    'fr',
    'hi',
    'ja',
    'ko',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
