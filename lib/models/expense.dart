import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final String id;
  final double amount;
  final String category;
  final DateTime date;
  final String description;
  final double? convertedAmount;
  final String currency;
  final bool needsConversion;
  final String? receiptPath;

  const Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    required this.description,
    this.convertedAmount,
    this.currency = 'EUR',
    this.needsConversion = false,
    this.receiptPath,
  });

  // Convert to Map for Hive storage (without adapters)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'description': description,
      'convertedAmount': convertedAmount,
      'currency': currency,
      'needsConversion': needsConversion,
      'receiptPath': receiptPath,
    };
  }

  // Create from Map
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
      description: map['description'] as String,
      convertedAmount: map['convertedAmount'] != null 
          ? (map['convertedAmount'] as num).toDouble() 
          : null,
      currency: map['currency'] as String? ?? 'EUR',
      needsConversion: map['needsConversion'] as bool? ?? false,
      receiptPath: map['receiptPath'] as String?,
    );
  }

  // Copy with method
  Expense copyWith({
    String? id,
    double? amount,
    String? category,
    DateTime? date,
    String? description,
    double? convertedAmount,
    String? currency,
    bool? needsConversion,
    String? receiptPath,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      description: description ?? this.description,
      convertedAmount: convertedAmount ?? this.convertedAmount,
      currency: currency ?? this.currency,
      needsConversion: needsConversion ?? this.needsConversion,
      receiptPath: receiptPath ?? this.receiptPath,
    );
  }

  @override
  List<Object?> get props => [
        id,
        amount,
        category,
        date,
        description,
        convertedAmount,
        currency,
        needsConversion,
        receiptPath,
      ];
}
