// lib/models/transaction.dart
class ExpenseTransaction {
  final int? id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;

  ExpenseTransaction({
    this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category,
    };
  }

  static ExpenseTransaction fromMap(Map<String, dynamic> map) {
    return ExpenseTransaction(
      id: map['id'],
      title: map['title'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      category: map['category'],
    );
  }
}