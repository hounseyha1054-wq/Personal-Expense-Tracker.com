import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:personal_expense_tracker/core/services/keyboard_shortcut_service.dart';
import 'package:personal_expense_tracker/core/utils/platform_support.dart';
import 'package:personal_expense_tracker/core/widgets/card_container.dart';
import 'package:personal_expense_tracker/data/models/category_model.dart';
import 'package:personal_expense_tracker/data/models/transaction_model.dart';
import 'package:personal_expense_tracker/data/repositories/category_repository.dart';
import 'package:personal_expense_tracker/data/repositories/transaction_repository.dart';
import 'package:personal_expense_tracker/modules/transactions/controllers/transaction_controller.dart';
import 'package:personal_expense_tracker/modules/transactions/views/transactions_view.dart';

class _FakeTransactionRepository extends Fake implements TransactionRepository {
  final List<Map<String, String>> calls = [];

  @override
  Future<Map<String, dynamic>> getTransactions({
    String? type,
    String? categoryId,
    String? currency,
    String? startDate,
    String? endDate,
    String? search,
    int page = 1,
    int limit = 20,
    String sortBy = 'transactionDate',
    String sortOrder = 'desc',
  }) async {
    calls.add({'sortBy': sortBy, 'sortOrder': sortOrder});
    return {
      'transactions': <TransactionModel>[
        TransactionModel.fromJson({
          '_id': 't1',
          'type': 'expense',
          'amountMinor': 1250,
          'currency': 'USD',
          'description': 'Lunch with team',
          'paymentMethod': 'Cash',
          'transactionDate': '2026-03-04T12:30:00.000',
        }),
        TransactionModel.fromJson({
          '_id': 't2',
          'type': 'income',
          'amountMinor': 90000,
          'currency': 'USD',
          'description': 'Salary',
          'paymentMethod': 'Bank Transfer',
          'transactionDate': '2026-03-01T09:00:00.000',
        }),
      ],
      'pagination': {'totalPages': 1},
    };
  }
}

class _FakeCategoryRepository extends Fake implements CategoryRepository {
  @override
  Future<List<CategoryModel>> getCategories({String? type}) async => [];
}

Future<_FakeTransactionRepository> _pumpTransactions(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  addTearDown(Get.reset);

  final repo = _FakeTransactionRepository();
  Get.put<TransactionRepository>(repo);
  Get.put<CategoryRepository>(_FakeCategoryRepository());
  Get.put(TransactionController());

  await tester.pumpWidget(const GetMaterialApp(home: TransactionsView()));
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  group('Transactions on desktop', () {
    testWidgets('shows a table with one row per transaction', (tester) async {
      await _pumpTransactions(tester, const Size(1366, 768));

      expect(find.byKey(const Key('tx_row_t1')), findsOneWidget);
      expect(find.byKey(const Key('tx_row_t2')), findsOneWidget);
      expect(find.text('Lunch with team'), findsOneWidget);
      expect(find.text('Bank Transfer'), findsOneWidget);
      // Row actions are buttons, not a swipe gesture.
      expect(find.byType(Dismissible), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNWidgets(2));
      expect(find.byIcon(Icons.delete_outline_rounded), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('clicking the Amount header sorts by amount', (tester) async {
      final repo = await _pumpTransactions(tester, const Size(1366, 768));
      final controller = Get.find<TransactionController>();

      await tester.tap(find.text('AMOUNT').first);
      await tester.pumpAndSettle();

      expect(controller.sortBy.value, 'amountMinor');
      expect(repo.calls.last['sortBy'], 'amountMinor');
    });

    testWidgets('fits a narrow desktop window without overflow', (tester) async {
      await _pumpTransactions(tester, const Size(1024, 600));

      expect(find.byKey(const Key('tx_row_t1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('phones keep the swipeable card list', (tester) async {
      await _pumpTransactions(tester, const Size(390, 844));

      expect(find.byKey(const Key('tx_row_t1')), findsNothing);
      expect(find.byType(Dismissible), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    });
  });

  group('AppShortcuts', () {
    Future<List<String>> pumpShortcuts(WidgetTester tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        GetMaterialApp(
          home: Builder(
            builder: (context) => CallbackShortcuts(
              bindings: AppShortcuts.bindings(
                onNavigate: (i) => log.add('nav$i'),
                onNewTransaction: () => log.add('new'),
                onRefresh: () => log.add('refresh'),
                onShowHelp: () => AppShortcuts.showHelp(context),
              ),
              child: const Focus(autofocus: true, child: Scaffold(body: Text('page'))),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return log;
    }

    Future<void> pressAlt(WidgetTester tester, LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
    }

    testWidgets('Alt+digit navigates, Alt+N adds, Alt+R refreshes', (tester) async {
      final log = await pumpShortcuts(tester);

      await pressAlt(tester, LogicalKeyboardKey.digit1);
      await pressAlt(tester, LogicalKeyboardKey.digit2);
      await pressAlt(tester, LogicalKeyboardKey.digit3);
      await pressAlt(tester, LogicalKeyboardKey.digit4);
      await pressAlt(tester, LogicalKeyboardKey.keyN);
      await pressAlt(tester, LogicalKeyboardKey.keyR);

      // Index 2 is the mobile "Add" placeholder, so it is skipped.
      expect(log, ['nav0', 'nav1', 'nav3', 'nav4', 'new', 'refresh']);
    });

    testWidgets('plain keys without Alt do nothing', (tester) async {
      final log = await pumpShortcuts(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
      await tester.pumpAndSettle();

      expect(log, isEmpty);
    });

    testWidgets('F1 opens the help dialog', (tester) async {
      await pumpShortcuts(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.f1);
      await tester.pumpAndSettle();

      expect(find.byType(KeyboardShortcutsDialog), findsOneWidget);
      expect(find.text('Alt + N'), findsOneWidget);
    });
  });

  group('CardContainer', () {
    testWidgets('ink layer is above the card background, so hover is visible', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CardContainer(onTap: () {}, child: const Text('card')),
          ),
        ),
      );

      // The decorated box (background) must be an ancestor of the InkWell.
      final inkWell = find.descendant(
        of: find.byType(CardContainer),
        matching: find.byType(InkWell),
      );
      expect(inkWell, findsOneWidget);
      expect(
        find.ancestor(
          of: inkWell,
          matching: find.descendant(
            of: find.byType(CardContainer),
            matching: find.byType(DecoratedBox),
          ),
        ),
        findsOneWidget,
      );
    });
  });

  group('PlatformSupport', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('Windows has no push notifications or Google sign-in plugin', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(PlatformSupport.pushNotifications, isFalse);
      expect(PlatformSupport.googleSignIn, isFalse);
      expect(PlatformSupport.isDesktopOs, isTrue);
    });

    test('Android keeps both', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(PlatformSupport.pushNotifications, isTrue);
      expect(PlatformSupport.googleSignIn, isTrue);
      expect(PlatformSupport.isDesktopOs, isFalse);
    });
  });
}
