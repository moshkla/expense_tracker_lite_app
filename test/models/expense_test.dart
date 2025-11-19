import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker_lite_app/models/expense.dart';

void main() {
  group('Expense Model', () {
    test('should create an Expense with all fields', () {
      final date = DateTime(2025, 11, 18);
      final expense = Expense(
        id: 'test-id',
        amount: 50.0,
        category: 'food',
        date: date,
        description: 'Lunch',
        convertedAmount: 55.0,
        currency: 'EUR',
        needsConversion: false,
        receiptPath: '/path/to/receipt.jpg',
      );

      expect(expense.id, 'test-id');
      expect(expense.amount, 50.0);
      expect(expense.category, 'food');
      expect(expense.date, date);
      expect(expense.description, 'Lunch');
      expect(expense.convertedAmount, 55.0);
      expect(expense.currency, 'EUR');
      expect(expense.needsConversion, false);
      expect(expense.receiptPath, '/path/to/receipt.jpg');
    });

    test('should create an Expense with default values', () {
      final date = DateTime(2025, 11, 18);
      final expense = Expense(
        id: 'test-id',
        amount: 50.0,
        category: 'food',
        date: date,
        description: 'Lunch',
      );

      expect(expense.currency, 'EUR');
      expect(expense.needsConversion, false);
      expect(expense.convertedAmount, null);
      expect(expense.receiptPath, null);
    });

    test('should convert Expense to Map', () {
      final date = DateTime(2025, 11, 18, 12, 30);
      final expense = Expense(
        id: 'test-id',
        amount: 50.0,
        category: 'food',
        date: date,
        description: 'Lunch',
        convertedAmount: 55.0,
        currency: 'EUR',
        needsConversion: false,
        receiptPath: '/path/to/receipt.jpg',
      );

      final map = expense.toMap();

      expect(map['id'], 'test-id');
      expect(map['amount'], 50.0);
      expect(map['category'], 'food');
      expect(map['date'], date.toIso8601String());
      expect(map['description'], 'Lunch');
      expect(map['convertedAmount'], 55.0);
      expect(map['currency'], 'EUR');
      expect(map['needsConversion'], false);
      expect(map['receiptPath'], '/path/to/receipt.jpg');
    });

    test('should create Expense from Map', () {
      final date = DateTime(2025, 11, 18, 12, 30);
      final map = {
        'id': 'test-id',
        'amount': 50.0,
        'category': 'food',
        'date': date.toIso8601String(),
        'description': 'Lunch',
        'convertedAmount': 55.0,
        'currency': 'EUR',
        'needsConversion': false,
        'receiptPath': '/path/to/receipt.jpg',
      };

      final expense = Expense.fromMap(map);

      expect(expense.id, 'test-id');
      expect(expense.amount, 50.0);
      expect(expense.category, 'food');
      expect(expense.date, date);
      expect(expense.description, 'Lunch');
      expect(expense.convertedAmount, 55.0);
      expect(expense.currency, 'EUR');
      expect(expense.needsConversion, false);
      expect(expense.receiptPath, '/path/to/receipt.jpg');
    });

    test('should create Expense from Map with defaults', () {
      final date = DateTime(2025, 11, 18);
      final map = {
        'id': 'test-id',
        'amount': 50,
        'category': 'food',
        'date': date.toIso8601String(),
        'description': 'Lunch',
      };

      final expense = Expense.fromMap(map);

      expect(expense.currency, 'EUR');
      expect(expense.needsConversion, false);
      expect(expense.convertedAmount, null);
      expect(expense.receiptPath, null);
    });

    test('should copy Expense with new values', () {
      final date = DateTime(2025, 11, 18);
      final expense = Expense(
        id: 'test-id',
        amount: 50.0,
        category: 'food',
        date: date,
        description: 'Lunch',
      );

      final updatedExpense = expense.copyWith(
        amount: 75.0,
        convertedAmount: 82.5,
        needsConversion: false,
      );

      expect(updatedExpense.id, 'test-id');
      expect(updatedExpense.amount, 75.0);
      expect(updatedExpense.category, 'food');
      expect(updatedExpense.convertedAmount, 82.5);
      expect(updatedExpense.needsConversion, false);
    });

    test('should support equality comparison', () {
      final date = DateTime(2025, 11, 18);
      final expense1 = Expense(
        id: 'test-id',
        amount: 50.0,
        category: 'food',
        date: date,
        description: 'Lunch',
      );

      final expense2 = Expense(
        id: 'test-id',
        amount: 50.0,
        category: 'food',
        date: date,
        description: 'Lunch',
      );

      expect(expense1, equals(expense2));
    });

    test('should handle amount as integer in fromMap', () {
      final date = DateTime(2025, 11, 18);
      final map = {
        'id': 'test-id',
        'amount': 50,
        'category': 'food',
        'date': date.toIso8601String(),
        'description': 'Lunch',
        'convertedAmount': 55,
      };

      final expense = Expense.fromMap(map);

      expect(expense.amount, 50.0);
      expect(expense.convertedAmount, 55.0);
    });
  });
}
