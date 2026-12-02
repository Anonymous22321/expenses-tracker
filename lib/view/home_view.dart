import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/expense_model.dart';
import '../view_model/expense_view_model.dart';
import 'widgets/add_expense_sheet.dart';
import 'widgets/balance_card.dart';
import 'widgets/expense_tile.dart';

class HomeView extends GetView<ExpenseViewModel> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _buildMonthDropdown(),
        actions: [
          Obx(() {
            if (controller.isViewingCurrentMonth) return const SizedBox.shrink();
            return TextButton.icon(
              onPressed: () => controller.selectMonth(controller.currentYearMonth),
              icon: const Icon(Icons.today, size: 18),
              label: const Text('Current'),
            );
          }),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BalanceCard(),
            const SizedBox(height: 16),
            _buildCategoryFilter(),
            const SizedBox(height: 12),
            Obx(() => Text(
              controller.isViewingCurrentMonth
                  ? 'Transactions'
                  : 'Archived Transactions',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            )),
            const SizedBox(height: 8),
            Expanded(
              child: Obx(() {
                final items = controller.filteredExpenses;
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      controller.isViewingCurrentMonth
                          ? 'No expenses yet this month.\nTap + to add your first expense!'
                          : 'No expenses recorded for this month.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final expense = items[index];
                    return ExpenseTile(
                      expense: expense,
                      onDelete: () => controller.deleteExpense(expense.id),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: Obx(() {
        if (!controller.isViewingCurrentMonth) return const SizedBox.shrink();
        return FloatingActionButton.extended(
          onPressed: () => Get.bottomSheet(
            const AddExpenseSheet(),
            isScrollControlled: true,
          ),
          icon: const Icon(Icons.add),
          label: const Text('Add Expense'),
        );
      }),
    );
  }

  Widget _buildMonthDropdown() {
    return Obx(() {
      final months = controller.availableMonths;
      return DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: controller.selectedMonth.value,
          icon: const Icon(Icons.keyboard_arrow_down),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          items: months.map((month) {
            return DropdownMenuItem(
              value: month,
              child: Text(controller.formatMonthLabel(month)),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) controller.selectMonth(val);
          },
        ),
      );
    });
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
      height: 38,
      child: Obx(() {
        final selected = controller.selectedFilterCategory.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: const Text('All'),
                selected: selected == null,
                onSelected: (_) => controller.setCategoryFilter(null),
              ),
            ),
            ...ExpenseCategory.values.map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(category.name.capitalizeFirst!),
                  selected: selected == category,
                  onSelected: (_) => controller.setCategoryFilter(category),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}