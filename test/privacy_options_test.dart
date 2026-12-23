import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/main.dart';
import 'package:quick_choice/src/ads/privacy_options.dart';
import 'package:quick_choice/src/settings/app_preferences.dart';

void main() {
  late bool required;
  late int forms;
  late int changes;
  late PrivacyOptions options;

  setUp(() {
    required = false;
    forms = 0;
    changes = 0;
    options = PrivacyOptions(
      onChanged: () => changes++,
      checkRequired: () async => required,
      showForm: () async => forms++,
    );
  });

  Future<void> openPrivacy(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Privacy'), 200);
    await tester.ensureVisible(find.text('Privacy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy'));
    await tester.pumpAndSettle();
  }

  testWidgets('the privacy text is always reachable', (tester) async {
    await tester.pumpWidget(
      QuickChoiceApp(preferences: AppPreferences(), privacyOptions: options),
    );
    await openPrivacy(tester);
    expect(find.textContaining('Google AdMob'), findsOneWidget);
    expect(find.text('Ad privacy choices'), findsNothing);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Google AdMob'), findsNothing);
  });

  testWidgets('offers the consent form where it is required', (tester) async {
    required = true;
    await options.refresh();
    await tester.pumpWidget(
      QuickChoiceApp(preferences: AppPreferences(), privacyOptions: options),
    );
    await openPrivacy(tester);
    await tester.tap(find.text('Ad privacy choices'));
    await tester.pumpAndSettle();
    expect(forms, 1);
    expect(changes, 1);
  });

  testWidgets('no privacy entry without ads', (tester) async {
    await tester.pumpWidget(QuickChoiceApp(preferences: AppPreferences()));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Charcoal'), 200);
    expect(find.text('Privacy'), findsNothing);
  });

  test('a failing SDK does not throw', () async {
    final failing = PrivacyOptions(
      onChanged: () => changes++,
      checkRequired: () async => throw Exception('offline'),
      showForm: () async => throw Exception('offline'),
    );
    await failing.refresh();
    expect(failing.isRequired, isFalse);
    await failing.show();
    expect(changes, 1);
  });
}
