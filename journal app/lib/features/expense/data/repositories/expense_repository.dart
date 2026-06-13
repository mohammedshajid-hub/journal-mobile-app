import 'package:office_life_tracker/core/storage/hive_storage.dart';
import 'package:office_life_tracker/features/expense/data/models/expense_model.dart';

class ExpenseRepository {
  List<ExpenseModel> getAllExpenses() {
    final Map<dynamic, dynamic> data = HiveStorage.expensesBox.toMap();
    return data.values.map((val) => ExpenseModel.fromMap(val as Map)).toList();
  }

  Future<void> saveExpense(ExpenseModel expense) async {
    await HiveStorage.expensesBox.put(expense.id, expense.toMap());
  }

  Future<void> deleteExpense(String id) async {
    await HiveStorage.expensesBox.delete(id);
  }
}
