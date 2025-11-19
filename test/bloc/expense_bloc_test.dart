import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:expense_tracker_lite_app/bloc/expense_bloc.dart';
import 'package:expense_tracker_lite_app/bloc/expense_event.dart';
import 'package:expense_tracker_lite_app/bloc/expense_state.dart';
import 'package:expense_tracker_lite_app/models/expense.dart';
import 'package:expense_tracker_lite_app/services/hive_service.dart';
import 'package:expense_tracker_lite_app/services/currency_service.dart';
import 'package:expense_tracker_lite_app/services/export_service.dart';

// Mock classes
class MockHiveService extends Mock implements HiveService {}
class MockCurrencyService extends Mock implements CurrencyService {}
class MockExportService extends Mock implements ExportService {}

// Fake classes for mocktail
class FakeExpense extends Fake implements Expense {}

void main() {
  late ExpenseBloc expenseBloc;
  late MockHiveService mockHiveService;
  late MockCurrencyService mockCurrencyService;
  late MockExportService mockExportService;

  setUpAll(() {
    // Register fallback values for mocktail
    registerFallbackValue(FakeExpense());
  });

  setUp(() {
    mockHiveService = MockHiveService();
    mockCurrencyService = MockCurrencyService();
    mockExportService = MockExportService();

    expenseBloc = ExpenseBloc(
      hiveService: mockHiveService,
      currencyService: mockCurrencyService,
      exportService: mockExportService,
    );
  });

  tearDown(() {
    expenseBloc.close();
  });

  final testExpense = Expense(
    id: 'test-id',
    amount: 50.0,
    category: 'food',
    date: DateTime(2025, 11, 18),
    description: 'Test expense',
    currency: 'EUR',
  );

  group('ExpenseBloc', () {
    test('initial state is ExpenseInitial', () {
      expect(expenseBloc.state, ExpenseInitial());
    });

    blocTest<ExpenseBloc, ExpenseState>(
      'emits [ExpenseLoading, ExpenseLoaded] when LoadExpenses is added',
      build: () {
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 1);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(const LoadExpenses()),
      expect: () => [
        ExpenseLoading(),
        ExpenseLoaded(
          expenses: [testExpense],
          hasMore: false,
          currentPage: 0,
        ),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'emits [ExpenseLoaded] when LoadExpenses with isRefresh is added',
      build: () {
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 1);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(const LoadExpenses(isRefresh: true)),
      expect: () => [
        ExpenseLoaded(
          expenses: [testExpense],
          hasMore: false,
          currentPage: 0,
        ),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'emits [ExpenseOperationSuccess, ExpenseLoaded] when AddExpense is successful with conversion',
      build: () {
        when(() => mockCurrencyService.convertEurToUsd(any()))
            .thenAnswer((_) async => 55.0);
        when(() => mockHiveService.addExpense(any()))
            .thenAnswer((_) async => {});
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 1);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(AddExpense(testExpense)),
      expect: () => [
        isA<ExpenseOperationSuccess>(),
        isA<ExpenseLoaded>(),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'adds expense with needsConversion when conversion fails',
      build: () {
        when(() => mockCurrencyService.convertEurToUsd(any()))
            .thenAnswer((_) async => null);
        when(() => mockHiveService.addExpense(any()))
            .thenAnswer((_) async => {});
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => []);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 0);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(AddExpense(testExpense)),
      verify: (_) {
        verify(() => mockHiveService.addExpense(any(
          that: predicate<Expense>((e) => e.needsConversion == true),
        ))).called(1);
      },
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'emits [ExpenseOperationSuccess, ExpenseLoaded] when UpdateExpense is successful',
      build: () {
        when(() => mockHiveService.updateExpense(any()))
            .thenAnswer((_) async => {});
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 1);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(UpdateExpense(testExpense)),
      expect: () => [
        isA<ExpenseOperationSuccess>(),
        isA<ExpenseLoaded>(),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'emits [ExpenseOperationSuccess, ExpenseLoaded] when DeleteExpense is successful',
      build: () {
        when(() => mockHiveService.deleteExpense(any()))
            .thenAnswer((_) async => {});
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => []);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 0);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(const DeleteExpense('test-id')),
      expect: () => [
        isA<ExpenseOperationSuccess>(),
        isA<ExpenseLoaded>(),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'emits error state when AddExpense fails',
      build: () {
        when(() => mockCurrencyService.convertEurToUsd(any()))
            .thenThrow(Exception('Conversion failed'));
        return expenseBloc;
      },
      act: (bloc) => bloc.add(AddExpense(testExpense)),
      expect: () => [
        isA<ExpenseError>(),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'converts pending expenses when ConvertPendingExpenses is added',
      build: () {
        final pendingExpense = testExpense.copyWith(needsConversion: true);
        when(() => mockHiveService.getExpensesNeedingConversion())
            .thenAnswer((_) async => [pendingExpense]);
        when(() => mockCurrencyService.convertEurToUsd(any()))
            .thenAnswer((_) async => 55.0);
        when(() => mockHiveService.updateExpense(any()))
            .thenAnswer((_) async => {});
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 1);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(ConvertPendingExpenses()),
      expect: () => [
        isA<ExpenseLoaded>(),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'emits [ExpenseExporting, ExpenseExported, ExpenseLoaded] when CSV export is successful',
      build: () {
        when(() => mockHiveService.getAllExpenses())
            .thenAnswer((_) async => [testExpense]);
        when(() => mockExportService.exportToCsv(any()))
            .thenAnswer((_) async => '/path/to/file.csv');
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 1);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(const ExportExpenses(ExportFormat.csv)),
      expect: () => [
        ExpenseExporting(),
        const ExpenseExported('/path/to/file.csv', ExportFormat.csv),
        isA<ExpenseLoaded>(),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'emits [ExpenseExporting, ExpenseExported, ExpenseLoaded] when PDF export is successful',
      build: () {
        when(() => mockHiveService.getAllExpenses())
            .thenAnswer((_) async => [testExpense]);
        when(() => mockExportService.exportToPdf(any()))
            .thenAnswer((_) async => '/path/to/file.pdf');
        when(() => mockHiveService.getExpensesPaginated(
              page: any(named: 'page'),
              pageSize: any(named: 'pageSize'),
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 1);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(const ExportExpenses(ExportFormat.pdf)),
      expect: () => [
        ExpenseExporting(),
        const ExpenseExported('/path/to/file.pdf', ExportFormat.pdf),
        isA<ExpenseLoaded>(),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'emits error when export fails',
      build: () {
        when(() => mockHiveService.getAllExpenses())
            .thenAnswer((_) async => [testExpense]);
        when(() => mockExportService.exportToCsv(any()))
            .thenAnswer((_) async => null);
        return expenseBloc;
      },
      act: (bloc) => bloc.add(const ExportExpenses(ExportFormat.csv)),
      expect: () => [
        ExpenseExporting(),
        const ExpenseError('Failed to export expenses'),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'loads more expenses when LoadMoreExpenses is added',
      build: () {
        when(() => mockHiveService.getExpensesPaginated(
              page: 0,
              pageSize: 20,
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getExpensesPaginated(
              page: 1,
              pageSize: 20,
            )).thenAnswer((_) async => [testExpense]);
        when(() => mockHiveService.getTotalCount()).thenAnswer((_) async => 2);
        return expenseBloc;
      },
      seed: () => ExpenseLoaded(
        expenses: [testExpense],
        hasMore: true,
        currentPage: 0,
      ),
      act: (bloc) => bloc.add(LoadMoreExpenses()),
      expect: () => [
        ExpenseLoadingMore([testExpense]),
        ExpenseLoaded(
          expenses: [testExpense, testExpense],
          hasMore: false,
          currentPage: 1,
        ),
      ],
    );

    blocTest<ExpenseBloc, ExpenseState>(
      'does not load more when hasMore is false',
      build: () => expenseBloc,
      seed: () => ExpenseLoaded(
        expenses: [testExpense],
        hasMore: false,
        currentPage: 0,
      ),
      act: (bloc) => bloc.add(LoadMoreExpenses()),
      expect: () => [],
    );
  });
}
