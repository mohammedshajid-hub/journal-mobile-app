import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:office_life_tracker/features/expense/data/models/expense_model.dart';
import 'package:office_life_tracker/features/expense/data/repositories/expense_repository.dart';

final expenseRepositoryProvider = Provider((ref) => ExpenseRepository());

final expenseListProvider = StateNotifierProvider<ExpenseNotifier, List<ExpenseModel>>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return ExpenseNotifier(repository);
});

class ExpenseNotifier extends StateNotifier<List<ExpenseModel>> {
  final ExpenseRepository _repository;

  ExpenseNotifier(this._repository) : super([]) {
    loadExpenses();
  }

  void loadExpenses() {
    state = _repository.getAllExpenses();
  }

  Future<void> addExpense({
    required double amount,
    required String category,
    required String note,
    required DateTime date,
    required String paymentMethod,
  }) async {
    final expense = ExpenseModel.create(
      amount: amount,
      category: category,
      note: note,
      date: date,
      paymentMethod: paymentMethod,
    );
    await _repository.saveExpense(expense);
    loadExpenses();
  }

  Future<void> updateExpense(ExpenseModel updatedExpense) async {
    await _repository.saveExpense(updatedExpense);
    loadExpenses();
  }

  Future<void> deleteExpense(String id) async {
    await _repository.deleteExpense(id);
    loadExpenses();
  }

  double getTodayExpensesTotal() {
    final now = DateTime.now();
    double total = 0;
    for (final exp in state) {
      if (exp.date.year == now.year && exp.date.month == now.month && exp.date.day == now.day) {
        total += exp.amount;
      }
    }
    return total;
  }

  double getMonthExpensesTotal() {
    final now = DateTime.now();
    double total = 0;
    for (final exp in state) {
      if (exp.date.year == now.year && exp.date.month == now.month) {
        total += exp.amount;
      }
    }
    return total;
  }
}

// Filter state class
class ExpenseFilterState {
  final String searchQuery;
  final String category;
  final String dateFilterType; // 'All', 'Today', 'Yesterday', 'Week', 'Month', 'Custom'
  final DateTimeRange? customDateRange;

  ExpenseFilterState({
    this.searchQuery = '',
    this.category = 'All',
    this.dateFilterType = 'All',
    this.customDateRange,
  });

  ExpenseFilterState copyWith({
    String? searchQuery,
    String? category,
    String? dateFilterType,
    DateTimeRange? customDateRange,
  }) {
    return ExpenseFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      category: category ?? this.category,
      dateFilterType: dateFilterType ?? this.dateFilterType,
      customDateRange: customDateRange ?? this.customDateRange,
    );
  }
}

final expenseFilterProvider = StateProvider<ExpenseFilterState>((ref) => ExpenseFilterState());

final filteredExpensesProvider = Provider<List<ExpenseModel>>((ref) {
  final expenses = ref.watch(expenseListProvider);
  final filter = ref.watch(expenseFilterProvider);

  return expenses.where((expense) {
    // 1. Search Query
    if (filter.searchQuery.isNotEmpty &&
        !expense.note.toLowerCase().contains(filter.searchQuery.toLowerCase()) &&
        !expense.category.toLowerCase().contains(filter.searchQuery.toLowerCase())) {
      return false;
    }

    // 2. Category
    if (filter.category != 'All' && expense.category != filter.category) {
      return false;
    }

    // 3. Date Range
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expenseDate = DateTime(expense.date.year, expense.date.month, expense.date.day);

    switch (filter.dateFilterType) {
      case 'Today':
        return expenseDate.isAtSameMomentAs(today);
      case 'Yesterday':
        final yesterday = today.subtract(const Duration(days: 1));
        return expenseDate.isAtSameMomentAs(yesterday);
      case 'Week':
        // Last 7 days
        final sevenDaysAgo = today.subtract(const Duration(days: 6));
        return expenseDate.isAfter(sevenDaysAgo.subtract(const Duration(days: 1)));
      case 'Month':
        // This calendar month
        return expense.date.year == now.year && expense.date.month == now.month;
      case 'Custom':
        if (filter.customDateRange != null) {
          final start = DateTime(
            filter.customDateRange!.start.year,
            filter.customDateRange!.start.month,
            filter.customDateRange!.start.day,
          );
          final end = DateTime(
            filter.customDateRange!.end.year,
            filter.customDateRange!.end.month,
            filter.customDateRange!.end.day,
          );
          return expenseDate.isAfter(start.subtract(const Duration(days: 1))) &&
              expenseDate.isBefore(end.add(const Duration(days: 1)));
        }
        return true;
      case 'All':
      default:
        return true;
    }
  }).toList()..sort((a, b) => b.date.compareTo(a.date)); // Newest first
});
