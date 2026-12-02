import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/expense_model.dart';

class StorageService extends GetxService {
  final _box = GetStorage();
  final _expensesKey = 'all_expenses_list';
  final _defaultBudgetKey = 'default_monthly_budget';
  final _monthlyBudgetsKey = 'monthly_budgets_map';
  final _lastActiveMonthKey = 'last_active_month';

  List<ExpenseModel> loadAllExpenses() {
    final List<dynamic>? rawList = _box.read<List<dynamic>>(_expensesKey);
    if (rawList == null) return [];
    return rawList
        .map((item) => ExpenseModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> saveAllExpenses(List<ExpenseModel> expenses) async {
    final data = expenses.map((e) => e.toJson()).toList();
    await _box.write(_expensesKey, data);
  }

  // Loads the budget for a specific month ('yyyy-MM')
  double loadBudgetForMonth(String yearMonth) {
    final rawMap = _box.read(_monthlyBudgetsKey) ?? {};
    if (rawMap.containsKey(yearMonth)) {
      return (rawMap[yearMonth] as num).toDouble();
    }
    return _box.read<double>(_defaultBudgetKey) ?? 2000.0;
  }

  Future<void> saveBudgetForMonth(String yearMonth, double budget) async {
    final rawMap = Map<String, dynamic>.from(
      _box.read(_monthlyBudgetsKey) ?? {},
    );
    rawMap[yearMonth] = budget;
    await _box.write(_monthlyBudgetsKey, rawMap);
    await _box.write(_defaultBudgetKey, budget);
  }

  String? loadLastActiveMonth() {
    return _box.read<String>(_lastActiveMonthKey);
  }

  Future<void> saveLastActiveMonth(String yearMonth) async {
    await _box.write(_lastActiveMonthKey, yearMonth);
  }
}