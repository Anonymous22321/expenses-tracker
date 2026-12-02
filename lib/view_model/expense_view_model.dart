import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../data/models/expense_model.dart';
import '../data/services/storage_service.dart';

class ExpenseViewModel extends GetxController with WidgetsBindingObserver {
  final StorageService _storageService = Get.find<StorageService>();
  final _uuid = const Uuid();

  // Master list of all expenses (current + archived months)
  final RxList<ExpenseModel> allExpenses = <ExpenseModel>[].obs;

  // Active viewing month in 'yyyy-MM' format
  final RxString selectedMonth = ''.obs;
  final RxDouble monthlyBudget = 2000.0.obs;
  final Rx<ExpenseCategory?> selectedFilterCategory = Rx<ExpenseCategory?>(null);

  // Form Controllers
  final titleController = TextEditingController();
  final amountController = TextEditingController();
  final Rx<ExpenseCategory> selectedCategory = ExpenseCategory.food.obs;

  String get currentYearMonth => DateFormat('yyyy-MM').format(DateTime.now());

  bool get isViewingCurrentMonth => selectedMonth.value == currentYearMonth;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _loadInitialData();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkMonthRollover();
    }
  }

  Future<void> _loadInitialData() async {
    selectedMonth.value = currentYearMonth;
    allExpenses.assignAll(_storageService.loadAllExpenses());
    _sortExpenses();
    monthlyBudget.value = _storageService.loadBudgetForMonth(currentYearMonth);
    await _checkMonthRollover();
  }

  Future<void> _checkMonthRollover() async {
    final current = currentYearMonth;
    final lastActive = _storageService.loadLastActiveMonth();

    if (lastActive == null) {
      await _storageService.saveLastActiveMonth(current);
      return;
    }

    if (lastActive != current) {
      selectedMonth.value = current;
      selectedFilterCategory.value = null;
      monthlyBudget.value = _storageService.loadBudgetForMonth(current);
      await _storageService.saveLastActiveMonth(current);

      final monthName = DateFormat('MMMM yyyy').format(DateTime.now());
      Get.snackbar(
        'New Month Started',
        'Switched to $monthName. Previous months remain saved in your archive.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green [700],
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }
  }

  // Sorted list of available months ('yyyy-MM'), newest first
  List<String> get availableMonths {
    final months = <String>{currentYearMonth};
    for (final expense in allExpenses) {
      months.add(DateFormat('yyyy-MM').format(expense.date));
    }
    final sorted = months.toList()..sort((a, b) => b.compareTo(a));
    return sorted;
  }

  // Expenses belonging strictly to the selected month
  List<ExpenseModel> get monthExpenses {
    return allExpenses
        .where((e) => DateFormat('yyyy-MM').format(e.date) == selectedMonth.value)
        .toList();
  }

  // Expenses filtered by both selected month and selected category
  List<ExpenseModel> get filteredExpenses {
    final items = monthExpenses;
    if (selectedFilterCategory.value == null) return items;
    return items
        .where((e) => e.category == selectedFilterCategory.value)
        .toList();
  }

  double get totalSpent =>
      monthExpenses.fold(0.0, (sum, item) => sum + item.amount);

  double get remainingBalance => monthlyBudget.value - totalSpent;

  void selectMonth(String yearMonth) {
    selectedMonth.value = yearMonth;
    selectedFilterCategory.value = null;
    monthlyBudget.value = _storageService.loadBudgetForMonth(yearMonth);
  }

  String formatMonthLabel(String yearMonth) {
    final date = DateFormat('yyyy-MM').parse(yearMonth);
    return DateFormat('MMMM yyyy').format(date);
  }

  void addExpense() {
    final title = titleController.text.trim();
    final amount = double.tryParse(amountController.text.trim());

    if (title.isEmpty || amount == null || amount <= 0) {
      Get.snackbar(
        'Invalid Input',
        'Please enter a valid title and amount greater than 0.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent.withOpacity(0.9),
        colorText: Colors.white,
      );
      return;
    }

    // Ensure new expenses always land in the current real-world month
    if (!isViewingCurrentMonth) {
      selectMonth(currentYearMonth);
    }

    final newExpense = ExpenseModel(
      id: _uuid.v4(),
      title: title,
      amount: amount,
      date: DateTime.now(),
      category: selectedCategory.value,
    );

    allExpenses.add(newExpense);
    _sortExpenses();
    _storageService.saveAllExpenses(allExpenses);

    _clearForm();
    Get.back();
  }

  void deleteExpense(String id) {
    final removedIndex = allExpenses.indexWhere((e) => e.id == id);
    if (removedIndex == -1) return;

    final removedItem = allExpenses[removedIndex];
    allExpenses.removeAt(removedIndex);
    _storageService.saveAllExpenses(allExpenses);

    Get.snackbar(
      'Expense Deleted',
      '${removedItem.title} removed.',
      snackPosition: SnackPosition.BOTTOM,
      mainButton: TextButton(
        onPressed: () {
          allExpenses.insert(removedIndex, removedItem);
          _storageService.saveAllExpenses(allExpenses);
          if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
        },
        child: const Text('UNDO', style: TextStyle(color: Colors.amber)),
      ),
    );
  }

  void updateBudget(double newBudget) {
    if (newBudget > 0) {
      monthlyBudget.value = newBudget;
      _storageService.saveBudgetForMonth(selectedMonth.value, newBudget);
    }
  }

  void setCategoryFilter(ExpenseCategory? category) {
    selectedFilterCategory.value = category;
  }

  void _sortExpenses() {
    allExpenses.sort((a, b) => b.date.compareTo(a.date));
  }

  void _clearForm() {
    titleController.clear();
    amountController.clear();
    selectedCategory.value = ExpenseCategory.food;
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    titleController.dispose();
    amountController.dispose();
    super.onClose();
  }
}