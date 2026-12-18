import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:personal_expense_tracker/data/models/analytics_model.dart';
import 'package:personal_expense_tracker/data/repositories/analytics_repository.dart';
import 'package:personal_expense_tracker/modules/analytics/controllers/analytics_controller.dart';

CategorySpendingModel _cat(String type) => CategorySpendingModel(
      categoryId: type,
      categoryName: type,
      icon: 'x',
      color: '#000000',
      type: type,
      totalAmountMinor: 100,
      transactionCount: 1,
      percentage: 100,
    );

/// Repository whose category requests stay pending until the test completes them.
class _FakeRepo implements AnalyticsRepository {
  final List<String> categoryCalls = [];
  final List<Completer<List<CategorySpendingModel>>> pending = [];
  int summaryCalls = 0;
  bool hold = false;

  @override
  Future<List<CategorySpendingModel>> getCategories({
    String type = 'expense',
    String currency = 'USD',
    String? startDate,
    String? endDate,
  }) {
    categoryCalls.add(type);
    if (!hold) return Future.value([_cat(type)]);
    final c = Completer<List<CategorySpendingModel>>();
    pending.add(c);
    return c.future;
  }

  @override
  Future<List<MonthlyStatModel>> getMonthly({
    int? months,
    int? year,
    String currency = 'USD',
  }) async =>
      [];

  @override
  Future<DashboardSummaryModel> getSummary({
    String currency = 'USD',
    String? startDate,
    String? endDate,
  }) async {
    summaryCalls++;
    return DashboardSummaryModel.fromJson({'currency': currency});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeRepo repo;
  late AnalyticsController controller;

  setUp(() async {
    Get.reset();
    repo = _FakeRepo();
    Get.put<AnalyticsRepository>(repo);
    controller = Get.put(AnalyticsController());
    await pumpEventQueue();
  });

  test('initial load also prefetches the other type', () {
    expect(repo.categoryCalls, ['expense', 'income']);
    expect(controller.categoryBreakdown.single.type, 'expense');
  });

  test('switching type shows cached data at once, with no spinner', () async {
    repo.hold = true; // any further request would hang
    final summaryBefore = repo.summaryCalls;

    final switching = controller.setCategoryType('income');

    // Synchronously after the tap: data is there and no loading state.
    expect(controller.categoryBreakdown.single.type, 'income');
    expect(controller.isCategoryLoading.value, isFalse);
    expect(repo.summaryCalls, summaryBefore);

    for (final c in repo.pending) {
      c.complete([_cat('income')]);
    }
    await switching;
    expect(controller.categoryBreakdown.single.type, 'income');
  });

  test('a slow older response does not overwrite a newer selection', () async {
    await controller.selectMonth(0); // new period: nothing cached
    await pumpEventQueue();
    repo.hold = true;
    repo.pending.clear();

    controller.selectMonth(1); // request A (expense, Jan) stays pending
    final a = repo.pending.single;
    expect(controller.isCategoryLoading.value, isTrue);

    final b = controller.setCategoryType('income'); // request B
    final bReq = repo.pending.last;
    bReq.complete([_cat('income')]);
    await pumpEventQueue();
    a.complete([_cat('expense')]); // A arrives late
    for (final c in repo.pending) {
      if (!c.isCompleted) c.complete([_cat('expense')]);
    }
    await b;
    await pumpEventQueue();

    expect(controller.selectedCategoryType.value, 'income');
    expect(controller.categoryBreakdown.single.type, 'income');
    expect(controller.isCategoryLoading.value, isFalse);
  });
}
