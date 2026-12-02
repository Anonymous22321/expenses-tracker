enum ExpenseCategory { food, transport, shopping, bills, entertainment, other }

class ExpenseModel {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final ExpenseCategory category;

  ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category.name,
    };
  }

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: json['id'],
      title: json['title'],
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date']),
      category: ExpenseCategory.values.firstWhere(
            (e) => e.name == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
    );
  }
}