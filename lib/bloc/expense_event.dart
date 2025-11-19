import 'package:equatable/equatable.dart';
import '../models/expense.dart';

// Events
abstract class ExpenseEvent extends Equatable {
  const ExpenseEvent();

  @override
  List<Object?> get props => [];
}

class LoadExpenses extends ExpenseEvent {
  final bool isRefresh;
  
  const LoadExpenses({this.isRefresh = false});
  
  @override
  List<Object?> get props => [isRefresh];
}

class LoadMoreExpenses extends ExpenseEvent {}

class AddExpense extends ExpenseEvent {
  final Expense expense;

  const AddExpense(this.expense);

  @override
  List<Object> get props => [expense];
}

class UpdateExpense extends ExpenseEvent {
  final Expense expense;

  const UpdateExpense(this.expense);

  @override
  List<Object> get props => [expense];
}

class DeleteExpense extends ExpenseEvent {
  final String id;

  const DeleteExpense(this.id);

  @override
  List<Object> get props => [id];
}

class ConvertPendingExpenses extends ExpenseEvent {}

class ExportExpenses extends ExpenseEvent {
  final ExportFormat format;

  const ExportExpenses(this.format);

  @override
  List<Object> get props => [format];
}

enum ExportFormat { csv, pdf }
