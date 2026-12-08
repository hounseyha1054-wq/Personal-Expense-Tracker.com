import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:personal_expense_tracker/core/widgets/adaptive_sheet.dart';
import 'package:personal_expense_tracker/core/widgets/desktop_modal_page.dart';
import 'package:personal_expense_tracker/modules/auth/widgets/auth_split_layout.dart';

const _phone = Size(390, 844);
const _tablet = Size(800, 1000);
const _laptop = Size(1366, 768);
const _desktop = Size(1920, 1080);
const _shortDesktop = Size(1100, 520);

Future<void> _pumpAt(WidgetTester tester, Size size, Widget home) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(GetMaterialApp(home: home));
  await tester.pumpAndSettle();
}

Widget _formCard() {
  return Center(
    child: SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: const Card(
          child: SizedBox(height: 480, child: Center(child: Text('Sign in form'))),
        ),
      ),
    ),
  );
}

void main() {
  group('AuthSplitLayout', () {
    for (final size in [_phone, _tablet]) {
      testWidgets('shows only the form at ${size.width.toInt()}px', (tester) async {
        await _pumpAt(tester, size, Scaffold(body: AuthSplitLayout(child: _formCard())));
        expect(find.text('Sign in form'), findsOneWidget);
        expect(find.text('ExpenseTracker'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    for (final size in [_laptop, _desktop, _shortDesktop]) {
      testWidgets('shows brand panel beside the form at ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        await _pumpAt(tester, size, Scaffold(body: AuthSplitLayout(child: _formCard())));
        expect(find.text('Sign in form'), findsOneWidget);
        expect(find.text('ExpenseTracker'), findsOneWidget);
        // Brand panel is on the left, form on the right
        expect(
          tester.getCenter(find.text('ExpenseTracker')).dx,
          lessThan(tester.getCenter(find.text('Sign in form')).dx),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('showAdaptiveSheet', () {
    Widget opener() {
      return Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => showAdaptiveSheet(
                context: context,
                builder: (_) => const SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text('Sort by'), Text('Newest first'), Text('Oldest first')],
                    ),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
    }

    testWidgets('is a bottom sheet on a phone', (tester) async {
      await _pumpAt(tester, _phone, opener());
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final size in [_tablet, _desktop]) {
      testWidgets('is a centered dialog at ${size.width.toInt()}px', (tester) async {
        await _pumpAt(tester, size, opener());
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(Dialog), findsOneWidget);

        final rect = tester.getRect(find.byType(Dialog));
        final content = tester.getRect(find.text('Sort by'));
        expect(rect.center.dx, closeTo(size.width / 2, 1));
        expect(content.left, greaterThan(size.width / 2 - kAdaptiveDialogWidth / 2 - 1));
        expect(content.right, lessThan(size.width / 2 + kAdaptiveDialogWidth / 2 + 1));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('showAdaptiveGetSheet', () {
    Widget opener() {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => showAdaptiveGetSheet(
              Container(
                padding: const EdgeInsets.all(24),
                color: Colors.white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Choose language'),
                    TextButton(onPressed: () => Get.back(), child: const Text('Close')),
                  ],
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      );
    }

    testWidgets('opens as a dialog on desktop and closes with Get.back()', (tester) async {
      await _pumpAt(tester, _desktop, opener());
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Choose language'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Choose language'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('opens as a bottom sheet on a phone', (tester) async {
      await _pumpAt(tester, _phone, opener());
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Choose language'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('DesktopModalPage', () {
    Widget page() {
      return DesktopModalPage(
        child: Scaffold(
          appBar: AppBar(title: const Text('Add transaction')),
          body: const Center(child: Text('Form body')),
        ),
      );
    }

    testWidgets('fills the screen on a phone', (tester) async {
      await _pumpAt(tester, _phone, page());
      expect(tester.getSize(find.byType(Scaffold)), _phone);
      expect(tester.takeException(), isNull);
    });

    testWidgets('is a centered, limited-size window on desktop', (tester) async {
      await _pumpAt(tester, _desktop, page());
      final rect = tester.getRect(find.byType(Scaffold));
      expect(rect.width, 720);
      expect(rect.height, 860);
      expect(rect.center.dx, closeTo(_desktop.width / 2, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('shrinks to fit a short window', (tester) async {
      await _pumpAt(tester, _shortDesktop, page());
      final rect = tester.getRect(find.byType(Scaffold));
      expect(rect.height, lessThanOrEqualTo(_shortDesktop.height - 48));
      expect(tester.takeException(), isNull);
    });
  });
}
