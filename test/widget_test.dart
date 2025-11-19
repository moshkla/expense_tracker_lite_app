import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:expense_tracker_lite_app/bloc/expense_bloc.dart';
import 'package:expense_tracker_lite_app/bloc/expense_state.dart';
import 'package:expense_tracker_lite_app/screens/expense_list_screen.dart';
import 'package:expense_tracker_lite_app/services/hive_service.dart';
import 'package:expense_tracker_lite_app/services/currency_service.dart';
import 'package:expense_tracker_lite_app/services/export_service.dart';

// Mock classes
class MockHiveService extends Mock implements HiveService {}
class MockCurrencyService extends Mock implements CurrencyService {}
class MockExportService extends Mock implements ExportService {}
class MockExpenseBloc extends Mock implements ExpenseBloc {}

void main() {
  testWidgets('ExpenseListScreen shows empty state when no expenses',
      (WidgetTester tester) async {
    // Create mock bloc
    final mockBloc = MockExpenseBloc();
    
    when(() => mockBloc.state).thenReturn(
      const ExpenseLoaded(expenses: [], hasMore: false, currentPage: 0),
    );
    
    when(() => mockBloc.stream).thenAnswer(
      (_) => Stream.fromIterable([
        const ExpenseLoaded(expenses: [], hasMore: false, currentPage: 0),
      ]),
    );

    // Build our app
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ExpenseBloc>.value(
          value: mockBloc,
          child: const ExpenseListScreen(),
        ),
      ),
    );

    // Wait for widgets to settle
    await tester.pumpAndSettle();

    // Verify empty state is shown
    expect(find.text('No expenses yet'), findsOneWidget);
  });

  testWidgets('ExpenseListScreen shows app bar with title',
      (WidgetTester tester) async {
    final mockBloc = MockExpenseBloc();
    
    when(() => mockBloc.state).thenReturn(
      const ExpenseLoaded(expenses: [], hasMore: false, currentPage: 0),
    );
    
    when(() => mockBloc.stream).thenAnswer(
      (_) => Stream.fromIterable([
        const ExpenseLoaded(expenses: [], hasMore: false, currentPage: 0),
      ]),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ExpenseBloc>.value(
          value: mockBloc,
          child: const ExpenseListScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify app bar
    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsOneWidget);
  });

  testWidgets('ExpenseListScreen has floating action button',
      (WidgetTester tester) async {
    final mockBloc = MockExpenseBloc();
    
    when(() => mockBloc.state).thenReturn(
      const ExpenseLoaded(expenses: [], hasMore: false, currentPage: 0),
    );
    
    when(() => mockBloc.stream).thenAnswer(
      (_) => Stream.fromIterable([
        const ExpenseLoaded(expenses: [], hasMore: false, currentPage: 0),
      ]),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ExpenseBloc>.value(
          value: mockBloc,
          child: const ExpenseListScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify FAB exists
    expect(find.byType(FloatingActionButton), findsWidgets);
  });
}

