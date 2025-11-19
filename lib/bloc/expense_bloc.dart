import 'package:flutter_bloc/flutter_bloc.dart';
import 'expense_event.dart';
import 'expense_state.dart';
import '../models/expense.dart';
import '../services/hive_service.dart';
import '../services/currency_service.dart';
import '../services/export_service.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final HiveService hiveService;
  final CurrencyService currencyService;
  final ExportService exportService;

  static const int pageSize = 10;

  ExpenseBloc({
    required this.hiveService,
    required this.currencyService,
    required this.exportService,
  }) : super(ExpenseInitial()) {
    on<LoadExpenses>(_onLoadExpenses);
    on<LoadMoreExpenses>(_onLoadMoreExpenses);
    on<AddExpense>(_onAddExpense);
    on<UpdateExpense>(_onUpdateExpense);
    on<DeleteExpense>(_onDeleteExpense);
    on<ConvertPendingExpenses>(_onConvertPendingExpenses);
    on<ExportExpenses>(_onExportExpenses);
  }

  Future<void> _onLoadExpenses(
    LoadExpenses event,
    Emitter<ExpenseState> emit,
  ) async {
    try {
      if (!event.isRefresh) {
        emit(ExpenseLoading());
      }

      final expenses = await hiveService.getExpensesPaginated(
        page: 0,
        pageSize: pageSize,
      );
      
      final totalCount = await hiveService.getTotalCount();
      final hasMore = expenses.length < totalCount;

      emit(ExpenseLoaded(
        expenses: expenses,
        hasMore: hasMore,
        currentPage: 0,
      ));
    } catch (e) {
      emit(ExpenseError('Failed to load expenses: $e'));
    }
  }

  Future<void> _onLoadMoreExpenses(
    LoadMoreExpenses event,
    Emitter<ExpenseState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ExpenseLoaded || !currentState.hasMore) {
      return;
    }

    try {
      emit(ExpenseLoadingMore(currentState.expenses));

      final nextPage = currentState.currentPage + 1;
      final newExpenses = await hiveService.getExpensesPaginated(
        page: nextPage,
        pageSize: pageSize,
      );

      final allExpenses = [...currentState.expenses, ...newExpenses];
      final totalCount = await hiveService.getTotalCount();
      final hasMore = allExpenses.length < totalCount;

      emit(ExpenseLoaded(
        expenses: allExpenses,
        hasMore: hasMore,
        currentPage: nextPage,
      ));
    } catch (e) {
      emit(ExpenseError('Failed to load more expenses: $e'));
    }
  }

  Future<void> _onAddExpense(
    AddExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    try {
      // Check if we need to convert currency
      Expense expenseToAdd = event.expense;
      
      final convertedAmount = await currencyService.convertEurToUsd(
        event.expense.amount,
      );
      
      if (convertedAmount != null) {
        expenseToAdd = event.expense.copyWith(
          convertedAmount: convertedAmount,
          needsConversion: false,
        );
      } else {
        // Store without conversion, will convert later when online
        expenseToAdd = event.expense.copyWith(
          needsConversion: true,
        );
      }

      await hiveService.addExpense(expenseToAdd);

      // Reload expenses
      final expenses = await hiveService.getExpensesPaginated(
        page: 0,
        pageSize: pageSize,
      );
      
      final totalCount = await hiveService.getTotalCount();
      final hasMore = expenses.length < totalCount;

      emit(ExpenseOperationSuccess('Expense added successfully', expenses));
      emit(ExpenseLoaded(
        expenses: expenses,
        hasMore: hasMore,
        currentPage: 0,
      ));
    } catch (e) {
      emit(ExpenseError('Failed to add expense: $e'));
    }
  }

  Future<void> _onUpdateExpense(
    UpdateExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    try {
      await hiveService.updateExpense(event.expense);

      final expenses = await hiveService.getExpensesPaginated(
        page: 0,
        pageSize: pageSize,
      );
      
      final totalCount = await hiveService.getTotalCount();
      final hasMore = expenses.length < totalCount;

      emit(ExpenseOperationSuccess('Expense updated successfully', expenses));
      emit(ExpenseLoaded(
        expenses: expenses,
        hasMore: hasMore,
        currentPage: 0,
      ));
    } catch (e) {
      emit(ExpenseError('Failed to update expense: $e'));
    }
  }

  Future<void> _onDeleteExpense(
    DeleteExpense event,
    Emitter<ExpenseState> emit,
  ) async {
    try {
      await hiveService.deleteExpense(event.id);

      final expenses = await hiveService.getExpensesPaginated(
        page: 0,
        pageSize: pageSize,
      );
      
      final totalCount = await hiveService.getTotalCount();
      final hasMore = expenses.length < totalCount;

      emit(ExpenseOperationSuccess('Expense deleted successfully', expenses));
      emit(ExpenseLoaded(
        expenses: expenses,
        hasMore: hasMore,
        currentPage: 0,
      ));
    } catch (e) {
      emit(ExpenseError('Failed to delete expense: $e'));
    }
  }

  Future<void> _onConvertPendingExpenses(
    ConvertPendingExpenses event,
    Emitter<ExpenseState> emit,
  ) async {
    try {
      final pendingExpenses = await hiveService.getExpensesNeedingConversion();

      if (pendingExpenses.isEmpty) {
        return; // No pending expenses to convert
      }

      for (final expense in pendingExpenses) {
        final convertedAmount = await currencyService.convertEurToUsd(
          expense.amount,
        );

        if (convertedAmount != null) {
          final updatedExpense = expense.copyWith(
            convertedAmount: convertedAmount,
            needsConversion: false,
          );
          await hiveService.updateExpense(updatedExpense);
        }
      }

      // Only reload if we're not already in a loaded state
      // This prevents duplicate items when reconnecting
      if (state is! ExpenseLoaded && state is! ExpenseLoadingMore) {
        add(const LoadExpenses(isRefresh: true));
      } else if (state is ExpenseLoaded) {
        // Silently update the current loaded state with converted expenses
        final currentState = state as ExpenseLoaded;
        final updatedExpenses = await hiveService.getExpensesPaginated(
          page: 0,
          pageSize: pageSize * (currentState.currentPage + 1),
        );
        
        final totalCount = await hiveService.getTotalCount();
        final hasMore = updatedExpenses.length < totalCount;

        emit(ExpenseLoaded(
          expenses: updatedExpenses,
          hasMore: hasMore,
          currentPage: currentState.currentPage,
        ));
      }
    } catch (e) {
      emit(ExpenseError('Failed to convert pending expenses: $e'));
    }
  }

  Future<void> _onExportExpenses(
    ExportExpenses event,
    Emitter<ExpenseState> emit,
  ) async {
    try {
      emit(ExpenseExporting());

      final allExpenses = await hiveService.getAllExpenses();

      String? filePath;
      if (event.format == ExportFormat.csv) {
        filePath = await exportService.exportToCsv(allExpenses);
      } else {
        filePath = await exportService.exportToPdf(allExpenses);
      }

      if (filePath != null) {
        emit(ExpenseExported(filePath, event.format));
        
        // Return to loaded state
        final expenses = await hiveService.getExpensesPaginated(
          page: 0,
          pageSize: pageSize,
        );
        
        final totalCount = await hiveService.getTotalCount();
        final hasMore = expenses.length < totalCount;

        emit(ExpenseLoaded(
          expenses: expenses,
          hasMore: hasMore,
          currentPage: 0,
        ));
      } else {
        emit(const ExpenseError('Failed to export expenses'));
      }
    } catch (e) {
      emit(ExpenseError('Export failed: $e'));
    }
  }
}
