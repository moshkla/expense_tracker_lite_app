import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_lite_app/models/expense.dart';
import 'package:expense_tracker_lite_app/services/hive_service.dart';
import 'package:hive/hive.dart';
import 'package:hive_test/hive_test.dart';

void main() {
  late HiveService hiveService;
  late Box expensesBox;

  setUp(() async {
    // Setup in-memory Hive for testing
    await setUpTestHive();
    expensesBox = await Hive.openBox('expenses');
    hiveService = HiveService();
  });

  tearDown(() async {
    await expensesBox.clear();
    await expensesBox.close();
    await tearDownTestHive();
  });

  group('HiveService', () {
    final testExpense = Expense(
      id: 'test-id-1',
      amount: 50.0,
      category: 'food',
      date: DateTime(2025, 11, 18),
      description: 'Test expense',
      currency: 'EUR',
    );

    test('addExpense adds an expense successfully', () async {
      await hiveService.addExpense(testExpense);

      final expenses = await hiveService.getAllExpenses();
      expect(expenses.length, 1);
      expect(expenses.first.id, testExpense.id);
    });

    test('getAllExpenses returns all expenses sorted by date', () async {
      final expense1 = testExpense.copyWith(
        id: 'id-1',
        date: DateTime(2025, 11, 18),
      );
      final expense2 = testExpense.copyWith(
        id: 'id-2',
        date: DateTime(2025, 11, 19),
      );
      final expense3 = testExpense.copyWith(
        id: 'id-3',
        date: DateTime(2025, 11, 17),
      );

      await hiveService.addExpense(expense1);
      await hiveService.addExpense(expense2);
      await hiveService.addExpense(expense3);

      final expenses = await hiveService.getAllExpenses();

      expect(expenses.length, 3);
      // Should be sorted newest first
      expect(expenses[0].id, 'id-2');
      expect(expenses[1].id, 'id-1');
      expect(expenses[2].id, 'id-3');
    });

    test('getExpensesPaginated returns paginated results', () async {
      // Add 25 expenses
      for (int i = 0; i < 25; i++) {
        await hiveService.addExpense(
          testExpense.copyWith(
            id: 'id-$i',
            date: DateTime(2025, 11, 18).add(Duration(hours: i)),
          ),
        );
      }

      final page1 = await hiveService.getExpensesPaginated(page: 0, pageSize: 10);
      final page2 = await hiveService.getExpensesPaginated(page: 1, pageSize: 10);
      final page3 = await hiveService.getExpensesPaginated(page: 2, pageSize: 10);

      expect(page1.length, 10);
      expect(page2.length, 10);
      expect(page3.length, 5);
    });

    test('updateExpense updates an existing expense', () async {
      await hiveService.addExpense(testExpense);

      final updatedExpense = testExpense.copyWith(
        amount: 75.0,
        description: 'Updated expense',
      );

      await hiveService.updateExpense(updatedExpense);

      final expenses = await hiveService.getAllExpenses();
      expect(expenses.length, 1);
      expect(expenses.first.amount, 75.0);
      expect(expenses.first.description, 'Updated expense');
    });

    test('deleteExpense removes an expense', () async {
      await hiveService.addExpense(testExpense);
      expect((await hiveService.getAllExpenses()).length, 1);

      await hiveService.deleteExpense(testExpense.id);

      expect((await hiveService.getAllExpenses()).length, 0);
    });

    test('getExpensesNeedingConversion returns only unconverted expenses', () async {
      final expense1 = testExpense.copyWith(
        id: 'id-1',
        needsConversion: true,
      );
      final expense2 = testExpense.copyWith(
        id: 'id-2',
        needsConversion: false,
      );
      final expense3 = testExpense.copyWith(
        id: 'id-3',
        needsConversion: true,
      );

      await hiveService.addExpense(expense1);
      await hiveService.addExpense(expense2);
      await hiveService.addExpense(expense3);

      final needingConversion = await hiveService.getExpensesNeedingConversion();

      expect(needingConversion.length, 2);
      expect(needingConversion.every((e) => e.needsConversion), true);
    });

    test('getTotalCount returns correct count', () async {
      expect(await hiveService.getTotalCount(), 0);

      await hiveService.addExpense(testExpense);
      expect(await hiveService.getTotalCount(), 1);

      await hiveService.addExpense(testExpense.copyWith(id: 'id-2'));
      expect(await hiveService.getTotalCount(), 2);
    });

    test('clearAll removes all expenses', () async {
      await hiveService.addExpense(testExpense);
      await hiveService.addExpense(testExpense.copyWith(id: 'id-2'));

      expect(await hiveService.getTotalCount(), 2);

      await hiveService.clearAll();

      expect(await hiveService.getTotalCount(), 0);
    });

    test('handles empty pagination gracefully', () async {
      final expenses = await hiveService.getExpensesPaginated(
        page: 0,
        pageSize: 10,
      );

      expect(expenses, isEmpty);
    });

    test('handles pagination beyond available data', () async {
      await hiveService.addExpense(testExpense);

      final expenses = await hiveService.getExpensesPaginated(
        page: 5,
        pageSize: 10,
      );

      expect(expenses, isEmpty);
    });

    test('preserves all expense properties through storage', () async {
      final expense = Expense(
        id: 'complex-id',
        amount: 123.45,
        category: 'transport',
        date: DateTime(2025, 11, 18, 14, 30, 45),
        description: 'Complex expense with special chars',
        convertedAmount: 135.80,
        currency: 'EUR',
        needsConversion: false,
        receiptPath: '/path/to/receipt.jpg',
      );

      await hiveService.addExpense(expense);

      final retrieved = (await hiveService.getAllExpenses()).first;

      expect(retrieved.id, expense.id);
      expect(retrieved.amount, expense.amount);
      expect(retrieved.category, expense.category);
      expect(retrieved.date, expense.date);
      expect(retrieved.description, expense.description);
      expect(retrieved.convertedAmount, expense.convertedAmount);
      expect(retrieved.currency, expense.currency);
      expect(retrieved.needsConversion, expense.needsConversion);
      expect(retrieved.receiptPath, expense.receiptPath);
    });
  });
}
