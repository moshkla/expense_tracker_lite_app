import 'package:equatable/equatable.dart';
import '../models/expense.dart';
import 'expense_event.dart';

// States
abstract class ExpenseState extends Equatable {
  const ExpenseState();

  @override
  List<Object?> get props => [];
}

class ExpenseInitial extends ExpenseState {}

class ExpenseLoading extends ExpenseState {}

class ExpenseLoaded extends ExpenseState {
  final List<Expense> expenses;
  final bool hasMore;
  final int currentPage;

  const ExpenseLoaded({
    required this.expenses,
    this.hasMore = true,
    this.currentPage = 0,
  });

  ExpenseLoaded copyWith({
    List<Expense>? expenses,
    bool? hasMore,
    int? currentPage,
  }) {
    return ExpenseLoaded(
      expenses: expenses ?? this.expenses,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [expenses, hasMore, currentPage];
}

class ExpenseLoadingMore extends ExpenseState {
  final List<Expense> currentExpenses;

  const ExpenseLoadingMore(this.currentExpenses);

  @override
  List<Object> get props => [currentExpenses];
}

class ExpenseError extends ExpenseState {
  final String message;

  const ExpenseError(this.message);

  @override
  List<Object> get props => [message];
}

class ExpenseOperationSuccess extends ExpenseState {
  final String message;
  final List<Expense> expenses;

  const ExpenseOperationSuccess(this.message, this.expenses);

  @override
  List<Object> get props => [message, expenses];
}

class ExpenseExporting extends ExpenseState {}

class ExpenseExported extends ExpenseState {
  final String filePath;
  final ExportFormat format;

  const ExpenseExported(this.filePath, this.format);

  @override
  List<Object> get props => [filePath, format];
}
