import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:personal_expense_tracker/core/localization/translation_service.dart';
import 'package:personal_expense_tracker/modules/onboarding/views/onboarding_view_fixed.dart';

Future<void> _pump(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GetMaterialApp(
      translations: AppTranslations(),
      locale: const Locale('en', 'US'),
      home: const OnboardingViewFixed(),
    ),
  );
  // Let the SVG asset load.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pumpAndSettle();
}

void main() {
  const sizes = {
    'phone': Size(390, 844),
    'small phone': Size(320, 568),
    'tablet': Size(800, 1000),
    'laptop': Size(1366, 768),
    'desktop': Size(1920, 1080),
    'short window': Size(1100, 420),
  };

  for (final entry in sizes.entries) {
    testWidgets('onboarding shows an image and fits on ${entry.key}', (tester) async {
      await _pump(tester, entry.value);

      expect(find.byType(SvgPicture), findsWidgets);
      expect(find.text('Take Control of Your Money'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('each of the three pages has its own image', (tester) async {
    await _pump(tester, const Size(390, 844));

    for (final title in [
      'Smart Categorization & Insights',
      'Start Your Financial Journey Today',
    ]) {
      await tester.tap(find.text('Next'));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.byType(SvgPicture), findsWidgets);
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Get Started'), findsOneWidget);
  });
}
