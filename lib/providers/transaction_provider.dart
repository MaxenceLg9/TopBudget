import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../db/database_helper.dart';

class TransactionProvider with ChangeNotifier {
  List<ExpenseTransaction> _transactions = [];
  List<ExpenseTransaction> _filteredTransactions = [];
  bool _isEconomyMode = false;
  double _budget = 1000;
  String _searchQuery = '';
  String _selectedCategory = '';
  DateTime _selectedMonth = DateTime.now();

  List<ExpenseTransaction> get transactions =>
      _filteredTransactions.isEmpty ? _transactions : _filteredTransactions;
  bool get isEconomyMode => _isEconomyMode;
  double get budget => _budget;
  String get selectedCategory => _selectedCategory;
  DateTime get selectedMonth => _selectedMonth;

  void showBudgetAlert(BuildContext context) {
    if (!_isEconomyMode) return;

    final remaining = budget - monthlyExpenses.abs();
    if (remaining < 0) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Attention : Vous avez dépassé votre budget de ${NumberFormat.currency(locale: 'fr_FR', symbol: '€').format(remaining.abs())} !',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  double get monthlyIncome => _transactions
      .where((t) => t.date.year == _selectedMonth.year &&
      t.date.month == _selectedMonth.month &&
      t.amount > 0)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get monthlyExpenses => _transactions
      .where((t) => t.date.year == _selectedMonth.year &&
      t.date.month == _selectedMonth.month &&
      t.amount < 0)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get monthlyBalance => monthlyIncome + monthlyExpenses;

  double get budgetPercentage =>
      _budget > 0 ? (monthlyExpenses.abs() / _budget).clamp(0.0, 1.0) : 0.0;

  String get selectedMonthFormatted =>
      DateFormat('MMMM yyyy', 'fr_FR').format(_selectedMonth);

  Future<void> loadTransactions() async {
    final dbHelper = DatabaseHelper.instance;
    _transactions = await dbHelper.getAllTransactions();
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    _applyFilters();
  }

  Future<void> addTransaction(ExpenseTransaction transaction) async {
    final dbHelper = DatabaseHelper.instance;
    final newTransaction = transaction.id == null
        ? transaction
        : transaction.copyWith(id: null); // S'assurer que l'id est null pour l'auto-génération
    await dbHelper.insert(newTransaction);
    await loadTransactions();

    if (_isEconomyMode && transaction.amount < 0) {
      final currentExpenses = monthlyExpenses.abs();
      if (currentExpenses > _budget) {
        final buildContext = transaction as dynamic;
        if (buildContext != null && buildContext.context != null) {
          showBudgetAlert(buildContext.context);
        }
      }
    }
    notifyListeners();
  }
  Future<void> updateTransaction(ExpenseTransaction transaction) async {
    final dbHelper = DatabaseHelper.instance;
    await dbHelper.update(transaction);
    await loadTransactions();
    notifyListeners();
  }

  Future<void> deleteTransaction(int id) async {
    final dbHelper = DatabaseHelper.instance;
    await dbHelper.delete(id);
    await loadTransactions();
    notifyListeners();
  }

  void selectMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    _applyFilters();
    notifyListeners();
  }

  void nextMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    _applyFilters();
    notifyListeners();
  }

  void previousMonth() {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredTransactions = _transactions.where((transaction) {
      final matchesSearch = transaction.title
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory.isEmpty ||
          transaction.category == _selectedCategory;
      final matchesMonth = transaction.date.year == _selectedMonth.year &&
          transaction.date.month == _selectedMonth.month;

      return matchesSearch && matchesCategory && matchesMonth;
    }).toList();

    notifyListeners();
  }

  void toggleEconomyMode() {
    _isEconomyMode = !_isEconomyMode;
    notifyListeners();
  }

  void setBudget(double newBudget) {
    _budget = newBudget;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  Map<String, double> get categoryTotals {
    final totals = <String, double>{};
    for (var transaction in _filteredTransactions.where((t) =>
    t.date.year == _selectedMonth.year &&
        t.date.month == _selectedMonth.month)) {
      totals[transaction.category] = (totals[transaction.category] ?? 0) + transaction.amount;
    }
    return totals;
  }

  List<double> get monthlyTrends {
    final trends = <double>[];
    final now = DateTime.now();
    for (var i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final monthlyTotal = _transactions
          .where((t) => t.date.year == month.year && t.date.month == month.month)
          .fold(0.0, (sum, t) => sum + t.amount);
      trends.add(monthlyTotal);
    }
    return trends;
  }
}