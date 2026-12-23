// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get modeChoose => '选人';

  @override
  String get modeTeams => '分组';

  @override
  String get modeOrder => '排序';

  @override
  String winners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '选 $count 人',
    );
    return '$_temp0';
  }

  @override
  String teams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 组',
    );
    return '$_temp0';
  }

  @override
  String get fewer => '减少';

  @override
  String get more => '增加';

  @override
  String get settings => '设置';

  @override
  String hintChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每人把一根手指放在屏幕上。\n将随机选出 $count 人。',
    );
    return '$_temp0';
  }

  @override
  String hintTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '每人把一根手指放在屏幕上。\n大家将被分成 $count 组。',
    );
    return '$_temp0';
  }

  @override
  String get hintOrder => '每人把一根手指放在屏幕上。\n将随机排出顺序。';

  @override
  String hintMoreFingers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '至少需要 $count 根手指',
    );
    return '$_temp0';
  }

  @override
  String hintTouchLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '这部手机最多只能同时识别 $count 根手指。\n请不超过 $count 人一起玩。',
    );
    return '$_temp0';
  }

  @override
  String get adBreakTitle => '广告时间';

  @override
  String get adBreakBody => '广告结束后马上开始下一轮。';

  @override
  String get close => '关闭';

  @override
  String get language => '语言';

  @override
  String get systemLanguage => '跟随设备';

  @override
  String get fingerColors => '手指颜色';

  @override
  String get paletteNeon => '霓虹';

  @override
  String get palettePastel => '柔和';

  @override
  String get paletteJewel => '宝石';

  @override
  String get paletteColorBlind => '色盲友好';

  @override
  String get background => '背景';

  @override
  String get backgroundBlack => '黑色';

  @override
  String get backgroundMidnight => '午夜紫';

  @override
  String get backgroundNavy => '藏青';

  @override
  String get backgroundCharcoal => '炭灰';

  @override
  String get privacy => '隐私';

  @override
  String get adPrivacyChoices => '广告隐私选项';

  @override
  String get privacyBody =>
      'QuickChoice 没有账号，开发者不会收集或存储任何与您有关的数据。您的触摸操作和设置只保留在本设备上。\n\n广告由 Google AdMob 提供。为了展示和衡量广告并防止欺诈，Google 可能会收集您的 IP 地址（可用于推断大致位置）、设备和广告标识符、您与广告的互动情况以及诊断信息。\n\nGoogle 如何使用这些数据：\npolicies.google.com/technologies/partner-sites\n\n您可以在设备设置中重置或删除广告 ID。如有疑问，请使用应用商店页面上的开发者联系方式。';
}
