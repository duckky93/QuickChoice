import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:quick_choice/main.dart';
import 'package:quick_choice/src/ads/privacy_options.dart';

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

  testWidgets('the privacy text is always reachable', (tester) async {
    await tester.pumpWidget(QuickChoiceApp(privacyOptions: options));
    await tester.tap(find.byTooltip('Privacy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Google AdMob'), findsOneWidget);
    expect(find.text('Ad privacy choices'), findsNothing);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Google AdMob'), findsNothing);
  });

  testWidgets('offers the consent form where it is required', (tester) async {
    required = true;
    await options.refresh();
    await tester.pumpWidget(QuickChoiceApp(privacyOptions: options));
    await tester.tap(find.byTooltip('Privacy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ad privacy choices'));
    await tester.pumpAndSettle();
    expect(forms, 1);
    expect(changes, 1);
  });

  testWidgets('fits a small phone next to the stepper', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(QuickChoiceApp(privacyOptions: options));
    final more = tester.getRect(find.byTooltip('More'));
    final privacy = tester.getRect(find.byTooltip('Privacy'));
    expect(more.overlaps(privacy), isFalse);
  });

  testWidgets('no privacy button without ads', (tester) async {
    await tester.pumpWidget(const QuickChoiceApp());
    expect(find.byTooltip('Privacy'), findsNothing);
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
