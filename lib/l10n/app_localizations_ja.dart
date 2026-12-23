// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get modeChoose => '選ぶ';

  @override
  String get modeTeams => 'チーム';

  @override
  String get modeOrder => '順番';

  @override
  String winners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count人を選ぶ',
    );
    return '$_temp0';
  }

  @override
  String teams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countチーム',
    );
    return '$_temp0';
  }

  @override
  String get fewer => '減らす';

  @override
  String get more => '増やす';

  @override
  String get settings => '設定';

  @override
  String hintChoose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '全員、画面に指を1本ずつ置いてください。\n$count人が選ばれます。',
    );
    return '$_temp0';
  }

  @override
  String hintTeams(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '全員、画面に指を1本ずつ置いてください。\n$countチームに分かれます。',
    );
    return '$_temp0';
  }

  @override
  String get hintOrder => '全員、画面に指を1本ずつ置いてください。\n順番を決めます。';

  @override
  String hintMoreFingers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '指が$count本以上必要です',
    );
    return '$_temp0';
  }

  @override
  String hintTouchLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'このスマートフォンで同時に認識できる指は$count本までです。\n$count人以下で遊んでください。',
    );
    return '$_temp0';
  }

  @override
  String get adBreakTitle => '広告が流れます';

  @override
  String get adBreakBody => '広告のあと、すぐに次のラウンドが始まります。';

  @override
  String get close => '閉じる';

  @override
  String get language => '言語';

  @override
  String get systemLanguage => '端末の設定に合わせる';

  @override
  String get fingerColors => '指の色';

  @override
  String get paletteNeon => 'ネオン';

  @override
  String get palettePastel => 'パステル';

  @override
  String get paletteJewel => 'ジュエル';

  @override
  String get paletteColorBlind => '色覚サポート';

  @override
  String get background => '背景';

  @override
  String get backgroundBlack => 'ブラック';

  @override
  String get backgroundMidnight => 'ミッドナイトパープル';

  @override
  String get backgroundNavy => 'ネイビー';

  @override
  String get backgroundCharcoal => 'チャコール';

  @override
  String get privacy => 'プライバシー';

  @override
  String get adPrivacyChoices => '広告のプライバシー設定';

  @override
  String get privacyBody =>
      'QuickChoice にアカウントはなく、開発者がお客様に関するデータを収集・保存することはありません。タッチ操作と設定はこの端末内にのみ残ります。\n\n広告は Google AdMob が配信しています。広告の表示と測定、不正防止のため、Google は IP アドレス（おおよその位置がわかる場合があります）、端末 ID と広告 ID、広告への操作、診断情報を収集することがあります。\n\nGoogle によるデータの使用方法：\npolicies.google.com/technologies/partner-sites\n\n広告 ID は端末の設定でリセットまたは削除できます。ご質問は、ストアのアプリページにある開発者の連絡先までお寄せください。';
}
