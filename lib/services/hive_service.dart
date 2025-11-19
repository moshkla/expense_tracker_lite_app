import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';

class HiveService {
  static const String _expensesBoxName = 'expenses';
  static Box<Map>? _expensesBox;

  // Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();
    _expensesBox = await Hive.openBox<Map>(_expensesBoxName);
  }

  // Get all expenses
  Future<List<Expense>> getAllExpenses() async {
    final box = _expensesBox!;
    final expenses = <Expense>[];
    
    for (var i = 0; i < box.length; i++) {
      final map = box.getAt(i);
      if (map != null) {
        expenses.add(Expense.fromMap(Map<String, dynamic>.from(map)));
      }
    }
    
    // Sort by date (newest first)
    expenses.sort((a, b) => b.date.compareTo(a.date));
    return expenses;
  }

  // Get paginated expenses
  Future<List<Expense>> getExpensesPaginated({
    required int page,
    required int pageSize,
  }) async {
    final allExpenses = await getAllExpenses();
    final startIndex = page * pageSize;
    final endIndex = startIndex + pageSize;
    
    if (startIndex >= allExpenses.length) {
      return [];
    }
    
    return allExpenses.sublist(
      startIndex,
      endIndex > allExpenses.length ? allExpenses.length : endIndex,
    );
  }

  // Add expense
  Future<void> addExpense(Expense expense) async {
    final box = _expensesBox!;
    await box.add(expense.toMap());
  }

  // Update expense
  Future<void> updateExpense(Expense expense) async {
    final box = _expensesBox!;
    
    // Find the actual index in the box (not from sorted list)
    int? indexToUpdate;
    for (var i = 0; i < box.length; i++) {
      final map = box.getAt(i);
      if (map != null) {
        final existingExpense = Expense.fromMap(Map<String, dynamic>.from(map));
        if (existingExpense.id == expense.id) {
          indexToUpdate = i;
          break;
        }
      }
    }
    
    // Update the expense if found
    if (indexToUpdate != null) {
      await box.putAt(indexToUpdate, expense.toMap());
    }
  }

  // Delete expense
  Future<void> deleteExpense(String id) async {
    final box = _expensesBox!;
    
    // Find the actual index in the box (not from sorted list)
    int? indexToDelete;
    for (var i = 0; i < box.length; i++) {
      final map = box.getAt(i);
      if (map != null) {
        final expense = Expense.fromMap(Map<String, dynamic>.from(map));
        if (expense.id == id) {
          indexToDelete = i;
          break;
        }
      }
    }
    
    // Delete the expense if found
    if (indexToDelete != null) {
      await box.deleteAt(indexToDelete);
    }
  }

  // Get expenses that need conversion
  Future<List<Expense>> getExpensesNeedingConversion() async {
    final allExpenses = await getAllExpenses();
    return allExpenses.where((e) => e.needsConversion).toList();
  }

  // Get total count
  Future<int> getTotalCount() async {
    return _expensesBox?.length ?? 0;
  }

  // Clear all expenses
  Future<void> clearAll() async {
    await _expensesBox?.clear();
  }

  // Close boxes
  static Future<void> close() async {
    await _expensesBox?.close();
  }
}
