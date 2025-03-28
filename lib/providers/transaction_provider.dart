// lib/providers/transaction_provider.dart
import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../db/database_helper.dart';

class TransactionProvider with ChangeNotifier {
  List<ExpenseTransaction> _transactions = [];
  List<ExpenseTransaction> _filteredTransactions = [];
  bool _isEconomyMode = false;
  double _budget = 1000;
  String _searchQuery = '';
  String _selectedCategory = '';

  double getMonthlyTotal() {
    return _calculateMonthlyTotal();
  }
  List<ExpenseTransaction> get transactions => _filteredTransactions.isEmpty ?
  _transactions : _filteredTransactions;
  bool get isEconomyMode => _isEconomyMode;
  double get budget => _budget;
  String get selectedCategory => _selectedCategory;

  Future<void> loadTransactions() async {
    final dbHelper = DatabaseHelper.instance;
    _transactions = await dbHelper.getAllTransactions();
    _applyFilters();
  }

  Future<void> addTransaction(ExpenseTransaction transaction) async {
    final dbHelper = DatabaseHelper.instance;
    await dbHelper.insert(transaction);
    await loadTransactions();

    if (isEconomyMode) {
      double monthlyTotal = _calculateMonthlyTotal();
      if (monthlyTotal > budget) {
        notifyListeners();
      }
    }
  }

  Future<void> deleteTransaction(int id) async {
    final dbHelper = DatabaseHelper.instance;
    await dbHelper.delete(id);
    await loadTransactions();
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

  void _applyFilters() {
    _filteredTransactions = _transactions.where((transaction) {
      bool matchesSearch = transaction.title
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
      bool matchesCategory = _selectedCategory.isEmpty ||
          transaction.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
    notifyListeners();
  }

  double _calculateMonthlyTotal() {
    final now = DateTime.now();
    return _transactions
        .where((t) => t.date.month == now.month && t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }
}