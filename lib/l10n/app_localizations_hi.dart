// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get modeChoose => 'चुनें';

  @override
  String get modeTeams => 'टीमें';

  @override
  String get modeOrder => 'क्रम';

  @override
  String winners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count विजेता',
      one: '$count विजेता',
    );
    return '$_temp0';
  }

  @override
  String teams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count टीमें',
      one: '$count टीम',
    );
    return '$_temp0';
  }

  @override
  String get fewer => 'कम करें';

  @override
  String get more => 'बढ़ाएँ';

  @override
  String get settings => 'सेटिंग';

  @override
  String hintChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सब लोग स्क्रीन पर एक-एक उँगली रखें।\n$count लोग चुने जाएँगे।',
      one: 'सब लोग स्क्रीन पर एक-एक उँगली रखें।\nएक व्यक्ति चुना जाएगा।',
    );
    return '$_temp0';
  }

  @override
  String hintTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सब लोग स्क्रीन पर एक-एक उँगली रखें।\nआपकी $count टीमें बनेंगी।',
      one: 'सब लोग स्क्रीन पर एक-एक उँगली रखें।\n$count टीम बनेगी।',
    );
    return '$_temp0';
  }

  @override
  String get hintOrder =>
      'सब लोग स्क्रीन पर एक-एक उँगली रखें।\nसबका क्रम तय होगा।';

  @override
  String hintMoreFingers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कम से कम $count उँगलियाँ चाहिए',
      one: 'कम से कम $count उँगली चाहिए',
    );
    return '$_temp0';
  }

  @override
  String hintTouchLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'यह फ़ोन एक साथ सिर्फ़ $count उँगलियाँ पहचान सकता है।\n$count या उससे कम लोग खेलें।',
      one: 'यह फ़ोन एक साथ सिर्फ़ $count उँगली पहचान सकता है।',
    );
    return '$_temp0';
  }

  @override
  String get adBreakTitle => 'छोटा विज्ञापन ब्रेक';

  @override
  String get adBreakBody => 'अगला राउंड विज्ञापन के तुरंत बाद शुरू होगा।';

  @override
  String get close => 'बंद करें';

  @override
  String get language => 'भाषा';

  @override
  String get systemLanguage => 'डिवाइस की भाषा';

  @override
  String get fingerColors => 'उँगलियों के रंग';

  @override
  String get paletteNeon => 'नियॉन';

  @override
  String get palettePastel => 'पेस्टल';

  @override
  String get paletteJewel => 'रत्न';

  @override
  String get paletteColorBlind => 'वर्णांधता के अनुकूल';

  @override
  String get background => 'बैकग्राउंड';

  @override
  String get backgroundBlack => 'काला';

  @override
  String get backgroundMidnight => 'गहरा बैंगनी';

  @override
  String get backgroundNavy => 'गहरा नीला';

  @override
  String get backgroundCharcoal => 'गहरा स्लेटी';

  @override
  String get privacy => 'निजता';

  @override
  String get adPrivacyChoices => 'विज्ञापन निजता विकल्प';

  @override
  String get privacyBody =>
      'QuickChoice में कोई खाता नहीं होता और इसका डेवलपर आपके बारे में कोई डेटा इकट्ठा या सेव नहीं करता। आपके टच और सेटिंग इसी डिवाइस पर रहते हैं।\n\nविज्ञापन Google AdMob दिखाता है। विज्ञापन दिखाने, उन्हें मापने और धोखाधड़ी रोकने के लिए Google आपका IP पता (जिससे आपकी अनुमानित जगह पता चल सकती है), डिवाइस और विज्ञापन पहचानकर्ता, विज्ञापनों के साथ आपका इंटरैक्शन और डायग्नोस्टिक जानकारी इकट्ठा कर सकता है।\n\nGoogle इस डेटा का इस्तेमाल कैसे करता है:\npolicies.google.com/technologies/partner-sites\n\nआप डिवाइस की सेटिंग में अपना विज्ञापन आईडी रीसेट कर सकते हैं या मिटा सकते हैं। कोई सवाल हो तो स्टोर पर ऐप के पेज पर दिए डेवलपर संपर्क का इस्तेमाल करें।';
}
