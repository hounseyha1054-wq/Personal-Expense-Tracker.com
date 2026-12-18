import 'package:get/get.dart';
import '../../../data/models/analytics_model.dart';
import '../../../data/repositories/analytics_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class AnalyticsController extends GetxController {
  final AnalyticsRepository _analyticsRepository = Get.find<AnalyticsRepository>();

  final RxBool isLoading = false.obs;
  final RxBool isCategoryLoading = false.obs;
  final RxString error = ''.obs;

  final Rx<DashboardSummaryModel?> summary = Rx<DashboardSummaryModel?>(null);
  final RxList<MonthlyStatModel> monthlyStats = <MonthlyStatModel>[].obs;
  final RxList<CategorySpendingModel> categoryBreakdown = <CategorySpendingModel>[].obs;

  // Selected filters
  final RxString selectedCurrency = 'USD'.obs; // 'USD' or 'KHR' - strictly isolated
  final RxInt selectedYear = DateTime.now().year.obs;
  final RxInt selectedMonth = DateTime.now().month.obs; // 0 = Whole Year, 1..12 = Jan..Dec
  final RxString selectedCategoryType = 'expense'.obs; // 'expense' or 'income'
  final RxInt touchedCategoryIndex = (-1).obs;
  final RxInt touchedBarIndex = (-1).obs;

  // Breakdowns already fetched, keyed by type + currency + period. Switching
  // between Expense and Income (or back to a month already seen) shows the
  // cached list at once and refreshes it quietly in the background.
  final Map<String, List<CategorySpendingModel>> _breakdownCache = {};
  int _breakdownRequestId = 0; // latest breakdown shown on screen
  int _loadRequestId = 0; // latest full reload
  int _cacheGeneration = 0; // bumped whenever the cache is cleared

  String _breakdownKey(String type) =>
      '$type|${selectedCurrency.value}|${selectedYear.value}|${selectedMonth.value}';

  String get _otherCategoryType =>
      selectedCategoryType.value == 'expense' ? 'income' : 'expense';

  static const List<String> monthNamesShort = [
    'All',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> monthNamesFull = [
    'Whole Year',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static List<String> get localizedMonthNamesShort => [
        'all_12m'.tr,
        'month_jan'.tr,
        'month_feb'.tr,
        'month_mar'.tr,
        'month_apr'.tr,
        'month_may'.tr,
        'month_jun'.tr,
        'month_jul'.tr,
        'month_aug'.tr,
        'month_sep'.tr,
        'month_oct'.tr,
        'month_nov'.tr,
        'month_dec'.tr,
      ];

  static List<String> get localizedMonthNamesFull => [
        'whole_year'.tr,
        'month_full_jan'.tr,
        'month_full_feb'.tr,
        'month_full_mar'.tr,
        'month_full_apr'.tr,
        'month_full_may'.tr,
        'month_full_jun'.tr,
        'month_full_jul'.tr,
        'month_full_aug'.tr,
        'month_full_sep'.tr,
        'month_full_oct'.tr,
        'month_full_nov'.tr,
        'month_full_dec'.tr,
      ];

  @override
  void onInit() {
    super.onInit();

    // Initialize with user's preferred currency from settings if available
    if (Get.isRegistered<AuthController>()) {
      final authCtrl = Get.find<AuthController>();
      final pref = authCtrl.userModel.value?.preferredCurrency;
      if (pref != null && pref.isNotEmpty) {
        selectedCurrency.value = pref;
      }

      // Automatically react when user changes default currency in Settings
      ever(authCtrl.userModel, (user) {
        if (user != null &&
            user.preferredCurrency.isNotEmpty &&
            user.preferredCurrency != selectedCurrency.value) {
          setCurrency(user.preferredCurrency);
        }
      });
    }

    loadData();
  }

  /// Switch active currency (USD vs KHR) - strictly separated analysis
  Future<void> setCurrency(String currency) async {
    if (selectedCurrency.value == currency && !isLoading.value) return;
    selectedCurrency.value = currency;
    touchedCategoryIndex.value = -1;
    await loadData();
  }

  /// Load monthly trends for the selected year and category breakdown for the selected period & currency
  Future<void> loadData() async {
    isLoading.value = true;
    error.value = '';
    // Data may have changed (new transaction, refresh): drop cached breakdowns
    // and make any breakdown request still in flight stale.
    _breakdownCache.clear();
    final generation = ++_cacheGeneration;
    final loadId = ++_loadRequestId;
    final requestId = ++_breakdownRequestId;
    final type = selectedCategoryType.value;
    final key = _breakdownKey(type);

    try {
      final range = _getDateRange(selectedYear.value, selectedMonth.value);

      final results = await Future.wait([
        _analyticsRepository.getMonthly(
          year: selectedYear.value,
          currency: selectedCurrency.value,
        ),
        _analyticsRepository.getCategories(
          type: type,
          currency: selectedCurrency.value,
          startDate: range['startDate'],
          endDate: range['endDate'],
        ),
        _analyticsRepository.getSummary(
          currency: selectedCurrency.value,
          startDate: range['startDate'],
          endDate: range['endDate'],
        ),
      ]);

      // A newer full reload started meanwhile: its result wins.
      if (loadId != _loadRequestId) return;

      final breakdown = results[1] as List<CategorySpendingModel>;
      if (generation == _cacheGeneration) _breakdownCache[key] = breakdown;
      monthlyStats.assignAll(results[0] as List<MonthlyStatModel>);
      // If the user changed type or month while this was loading, that newer
      // request owns the breakdown and period summary.
      if (requestId == _breakdownRequestId) {
        categoryBreakdown.assignAll(breakdown);
        summary.value = results[2] as DashboardSummaryModel;
        _prefetchBreakdown(_otherCategoryType);
      }
    } catch (e) {
      if (loadId == _loadRequestId) {
        error.value = 'Unable to load analytics: $e';
      }
    } finally {
      if (loadId == _loadRequestId) isLoading.value = false;
      if (requestId == _breakdownRequestId) isCategoryLoading.value = false;
    }
  }

  /// Select a specific month (0 for whole year, 1..12 for specific month)
  Future<void> selectMonth(int month) async {
    if (selectedMonth.value == month) return;
    selectedMonth.value = month;
    touchedCategoryIndex.value = -1;
    await _reloadPeriodBreakdown();
  }

  /// Change selected year
  Future<void> selectYear(int year) async {
    if (selectedYear.value == year) return;
    selectedYear.value = year;
    await loadData();
  }

  void previousYear() {
    selectYear(selectedYear.value - 1);
  }

  void nextYear() {
    selectYear(selectedYear.value + 1);
  }

  /// Switch category breakdown between Expense and Income
  Future<void> setCategoryType(String type) async {
    if (selectedCategoryType.value == type) return;
    selectedCategoryType.value = type;
    touchedCategoryIndex.value = -1;
    await _reloadPeriodBreakdown(refreshSummary: false);
  }

  /// Show the breakdown for the current type and period. A cached list is
  /// shown immediately with no spinner; the server copy then replaces it.
  Future<void> _reloadPeriodBreakdown({bool refreshSummary = true}) async {
    final requestId = ++_breakdownRequestId;
    final generation = _cacheGeneration;
    final type = selectedCategoryType.value;
    final key = _breakdownKey(type);
    final range = _getDateRange(selectedYear.value, selectedMonth.value);

    final cached = _breakdownCache[key];
    if (cached != null) {
      categoryBreakdown.assignAll(cached);
      isCategoryLoading.value = false;
    } else {
      isCategoryLoading.value = true;
    }

    // The period summary does not depend on Expense/Income, so a type switch
    // skips it. It never blocks the breakdown.
    if (refreshSummary) {
      _analyticsRepository
          .getSummary(
            currency: selectedCurrency.value,
            startDate: range['startDate'],
            endDate: range['endDate'],
          )
          .then((value) {
        if (requestId == _breakdownRequestId) summary.value = value;
      }).catchError((_) {
        // Keep existing summary on transient error
      });
    }

    try {
      final fresh = await _analyticsRepository.getCategories(
        type: type,
        currency: selectedCurrency.value,
        startDate: range['startDate'],
        endDate: range['endDate'],
      );
      if (generation == _cacheGeneration) _breakdownCache[key] = fresh;
      if (requestId != _breakdownRequestId) return;
      if (touchedCategoryIndex.value >= fresh.length) {
        touchedCategoryIndex.value = -1;
      }
      categoryBreakdown.assignAll(fresh);
      _prefetchBreakdown(_otherCategoryType);
    } catch (_) {
      // Keep existing data on transient error
    } finally {
      if (requestId == _breakdownRequestId) {
        isCategoryLoading.value = false;
      }
    }
  }

  /// Fetch a breakdown the user is likely to open next, without touching the UI.
  void _prefetchBreakdown(String type) {
    final key = _breakdownKey(type);
    if (_breakdownCache.containsKey(key)) return;
    final generation = _cacheGeneration;
    final range = _getDateRange(selectedYear.value, selectedMonth.value);
    _analyticsRepository
        .getCategories(
          type: type,
          currency: selectedCurrency.value,
          startDate: range['startDate'],
          endDate: range['endDate'],
        )
        .then((value) {
      // Skip if the data was reloaded meanwhile (the cache was cleared).
      if (generation == _cacheGeneration) {
        _breakdownCache.putIfAbsent(key, () => value);
      }
    }).catchError((_) {
      // Prefetch is best-effort
    });
  }

  Map<String, String> _getDateRange(int year, int month) {
    if (month == 0) {
      // Whole year
      return {
        'startDate': '$year-01-01',
        'endDate': '$year-12-31',
      };
    }

    final monthStr = month.toString().padLeft(2, '0');
    final lastDay = DateTime(year, month + 1, 0).day;
    return {
      'startDate': '$year-$monthStr-01',
      'endDate': '$year-$monthStr-$lastDay',
    };
  }

  // --- Computed Metrics for ABA Display ---

  String get activeCurrency => selectedCurrency.value;

  String get selectedPeriodTitle {
    if (selectedMonth.value == 0) {
      return '${'whole_year'.tr} ${selectedYear.value}';
    }
    return '${localizedMonthNamesFull[selectedMonth.value]} ${selectedYear.value}';
  }

  int get periodIncomeMinor {
    if (selectedMonth.value == 0) {
      return monthlyStats.fold<int>(0, (sum, m) => sum + m.incomeMinor);
    }
    final targetMonthStr = '${selectedYear.value}-${selectedMonth.value.toString().padLeft(2, '0')}';
    final stat = monthlyStats.firstWhereOrNull((m) => m.month == targetMonthStr);
    if (stat != null) return stat.incomeMinor;
    return summary.value?.periodSummary?.incomeMinor ?? 0;
  }

  int get periodExpenseMinor {
    if (selectedMonth.value == 0) {
      return monthlyStats.fold<int>(0, (sum, m) => sum + m.expenseMinor);
    }
    final targetMonthStr = '${selectedYear.value}-${selectedMonth.value.toString().padLeft(2, '0')}';
    final stat = monthlyStats.firstWhereOrNull((m) => m.month == targetMonthStr);
    if (stat != null) return stat.expenseMinor;
    return summary.value?.periodSummary?.expenseMinor ?? 0;
  }

  int get periodNetBalanceMinor {
    return periodIncomeMinor - periodExpenseMinor;
  }

  double get periodSavingsRate {
    if (periodIncomeMinor <= 0) return 0.0;
    final net = periodIncomeMinor - periodExpenseMinor;
    return (net / periodIncomeMinor) * 100;
  }

  int get dailyAverageExpenseMinor {
    int days;
    if (selectedMonth.value == 0) {
      final isLeapYear = (selectedYear.value % 4 == 0 && selectedYear.value % 100 != 0) || (selectedYear.value % 400 == 0);
      days = isLeapYear ? 366 : 365;
    } else {
      days = DateTime(selectedYear.value, selectedMonth.value + 1, 0).day;
    }
    if (days <= 0 || periodExpenseMinor <= 0) return 0;
    return (periodExpenseMinor / days).round();
  }

  int get periodTransactionCount {
    if (summary.value?.periodSummary != null) {
      return summary.value!.periodSummary!.transactionCount;
    }
    return categoryBreakdown.fold<int>(0, (sum, c) => sum + c.transactionCount);
  }

  CategorySpendingModel? get topCategory {
    if (categoryBreakdown.isEmpty) return null;
    return categoryBreakdown.first;
  }
}
