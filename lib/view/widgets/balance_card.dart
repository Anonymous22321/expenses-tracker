import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../view_model/expense_view_model.dart';

class BalanceCard extends GetView<ExpenseViewModel> {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$');

    return Obx(() {
      final isOverBudget = controller.remainingBalance < 0;
      final isArchived = !controller.isViewingCurrentMonth;

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isOverBudget
                ? [Colors.red.shade700, Colors.red.shade400]
                : isArchived
                ? [Colors.blueGrey.shade700, Colors.blueGrey.shade500]
                : [Colors.teal.shade700, Colors.teal.shade400],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isArchived
                      ? 'Archived Balance (${controller.formatMonthLabel(controller.selectedMonth.value)})'
                      : 'Remaining Balance',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                if (!isArchived)
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                    onPressed: () => _showBudgetDialog(context),
                    tooltip: 'Edit Monthly Budget',
                  ),
              ],
            ),
            Text(
              currency.format(controller.remainingBalance),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _statItem('Budget', currency.format(controller.monthlyBudget.value)),
                _statItem('Total Spent', currency.format(controller.totalSpent)),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _statItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  void _showBudgetDialog(BuildContext context) {
    final budgetController = TextEditingController(
      text: controller.monthlyBudget.value.toStringAsFixed(0),
    );
    Get.defaultDialog(
      title: 'Set Monthly Budget',
      content: TextField(
        controller: budgetController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: const InputDecoration(
          prefixText: '\$ ',
          border: OutlineInputBorder(),
        ),
      ),
      textConfirm: 'Save',
      textCancel: 'Cancel',
      onConfirm: () {
        final val = double.tryParse(budgetController.text);
        if (val != null && val > 0) {
          controller.updateBudget(val);
        }
        Get.back();
      },
    );
  }
}