// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get modeChoose => '뽑기';

  @override
  String get modeTeams => '팀';

  @override
  String get modeOrder => '순서';

  @override
  String winners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count명 뽑기',
    );
    return '$_temp0';
  }

  @override
  String teams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count팀',
    );
    return '$_temp0';
  }

  @override
  String get fewer => '줄이기';

  @override
  String get more => '늘리기';

  @override
  String get settings => '설정';

  @override
  String hintChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '모두 화면에 손가락을 하나씩 올려 주세요.\n$count명을 뽑습니다.',
    );
    return '$_temp0';
  }

  @override
  String hintTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '모두 화면에 손가락을 하나씩 올려 주세요.\n$count팀으로 나눕니다.',
    );
    return '$_temp0';
  }

  @override
  String get hintOrder => '모두 화면에 손가락을 하나씩 올려 주세요.\n순서를 정합니다.';

  @override
  String hintMoreFingers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '손가락이 $count개 이상 필요해요',
    );
    return '$_temp0';
  }

  @override
  String hintTouchLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '이 휴대전화는 손가락을 동시에 $count개까지만 인식해요.\n$count명 이하로 플레이해 주세요.',
    );
    return '$_temp0';
  }

  @override
  String get adBreakTitle => '잠시 광고가 나와요';

  @override
  String get adBreakBody => '광고가 끝나면 바로 다음 라운드가 시작돼요.';

  @override
  String get close => '닫기';

  @override
  String get language => '언어';

  @override
  String get systemLanguage => '기기 언어와 동일';

  @override
  String get fingerColors => '손가락 색상';

  @override
  String get paletteNeon => '네온';

  @override
  String get palettePastel => '파스텔';

  @override
  String get paletteJewel => '보석';

  @override
  String get paletteColorBlind => '색각 이상자용';

  @override
  String get background => '배경';

  @override
  String get backgroundBlack => '검정';

  @override
  String get backgroundMidnight => '미드나이트 퍼플';

  @override
  String get backgroundNavy => '네이비';

  @override
  String get backgroundCharcoal => '차콜';

  @override
  String get privacy => '개인정보 보호';

  @override
  String get adPrivacyChoices => '광고 개인정보 선택';

  @override
  String get privacyBody =>
      'QuickChoice에는 계정이 없으며, 개발자는 사용자에 관한 데이터를 수집하거나 저장하지 않습니다. 터치와 설정은 이 기기에만 남습니다.\n\n광고는 Google AdMob에서 제공합니다. 광고를 표시하고 측정하며 부정행위를 막기 위해 Google은 IP 주소(대략적인 위치를 알 수 있음), 기기 및 광고 식별자, 광고와의 상호작용, 진단 정보를 수집할 수 있습니다.\n\nGoogle의 데이터 사용 방식:\npolicies.google.com/technologies/partner-sites\n\n기기 설정에서 광고 ID를 재설정하거나 삭제할 수 있습니다. 궁금한 점은 스토어의 앱 페이지에 있는 개발자 연락처로 문의해 주세요.';
}
