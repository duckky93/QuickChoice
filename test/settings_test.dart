import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show BackButton, Scaffold;
import 'package:quick_choice/l10n/app_localizations.dart';
import 'package:quick_choice/main.dart';
import 'package:quick_choice/src/game/palette.dart';
import 'package:quick_choice/src/settings/app_preferences.dart';
import 'package:quick_choice/src/ui/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('saved settings', () {
    test('survive a restart', () async {
      SharedPreferences.setMockInitialValues({});
      (await AppPreferences.load())
        ..language = 'vi'
        ..palette = FingerPalette.colorBlind
        ..background = BoardBackground.navy;

      final restarted = await AppPreferences.load();
      expect(restarted.locale, const Locale('vi'));
      expect(restarted.palette, FingerPalette.colorBlind);
      expect(restarted.background, BoardBackground.navy);

      restarted.language = null;
      expect((await AppPreferences.load()).locale, isNull);
    });

    test('fall back to the defaults when unknown', () async {
      SharedPreferences.setMockInitialValues({
        'language': 'xx',
        'palette': 'gone',
        'background': 'gone',
      });
      final preferences = await AppPreferences.load();
      expect(preferences.locale, isNull);
      expect(preferences.palette, FingerPalette.neon);
      expect(preferences.background, BoardBackground.black);
    });
  });

  testWidgets('language and colors change at once', (tester) async {
    final preferences = AppPreferences();
    await tester.pumpWidget(QuickChoiceApp(preferences: preferences));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pastel'));
    await tester.pump();
    expect(preferences.palette, FingerPalette.pastel);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Tiếng Việt'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Tiếng Việt'));
    await tester.pumpAndSettle();
    expect(find.text('Cài đặt'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Xanh navy'), 200);
    await tester.ensureVisible(find.text('Xanh navy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xanh navy'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Thứ tự'), findsOneWidget);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      BoardBackground.navy.color,
    );
  });

  testWidgets('follows the device language, English if unsupported', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final (locale, text) in [
      (const Locale('fr', 'FR'), 'Équipes'),
      (const Locale('es', 'MX'), 'Equipos'),
      (const Locale('hi', 'IN'), 'टीमें'),
      (const Locale('ko', 'KR'), '순서'),
      (const Locale('ja', 'JP'), 'チーム'),
      (const Locale('zh', 'CN'), '分组'),
      (const Locale('vi', 'VN'), 'Đội'),
      (const Locale('de', 'DE'), 'Teams'),
    ]) {
      tester.platformDispatcher.localesTestValue = [locale];
      await tester.pumpWidget(
        QuickChoiceApp(key: UniqueKey(), preferences: AppPreferences()),
      );
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget, reason: '$locale');
    }
  });

  test('every language can be picked by name', () {
    expect(
      languageNames.keys.toSet(),
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
    );
  });

  for (final code in languageNames.keys) {
    testWidgets('$code fits a small phone', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final preferences = AppPreferences()..language = code;
      final l10n = lookupAppLocalizations(Locale(code));
      // Overflowing layouts fail the test by themselves.
      await tester.pumpWidget(QuickChoiceApp(preferences: preferences));
      final more = tester.getRect(find.byTooltip(l10n.more));
      final settings = tester.getRect(find.byTooltip(l10n.settings));
      expect(more.overlaps(settings), isFalse);
      for (final label in [l10n.modeChoose, l10n.modeTeams, l10n.modeOrder]) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        expect(paragraph.size.height, lessThan(30), reason: '$label wrapped');
      }
      await tester.tap(find.text(l10n.modeTeams));
      await tester.pump();
      await tester.tap(find.text(l10n.modeOrder));
      await tester.pump();
      await tester.tap(find.byTooltip(l10n.settings));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(l10n.backgroundCharcoal), 200);
    });
  }
}
