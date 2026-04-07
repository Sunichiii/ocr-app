import 'dart:typed_data';

import '../../domain/entities/expense.dart';
import '../../domain/services/amount_detection.dart';
import '../../domain/services/expense_categorizer.dart';

class ExpenseTrackerState {
  const ExpenseTrackerState({
    this.isProcessing = false,
    this.errorMessage,
    this.pendingImagePath,
    this.pendingImageBytes,
    this.extractedText,
    this.amountResult,
    this.categoryResult,
    this.expenses = const <ExpenseRecord>[],
    this.selectedDay,
  });

  final bool isProcessing;
  final String? errorMessage;
  final String? pendingImagePath;
  final Uint8List? pendingImageBytes;
  final String? extractedText;
  final AmountDetectionResult? amountResult;
  final CategoryDetectionResult? categoryResult;
  final List<ExpenseRecord> expenses;
  final DateTime? selectedDay;

  ExpenseTrackerState copyWith({
    bool? isProcessing,
    String? errorMessage,
    bool clearError = false,
    String? pendingImagePath,
    Uint8List? pendingImageBytes,
    String? extractedText,
    AmountDetectionResult? amountResult,
    CategoryDetectionResult? categoryResult,
    List<ExpenseRecord>? expenses,
    DateTime? selectedDay,
    bool clearPending = false,
  }) {
    return ExpenseTrackerState(
      isProcessing: isProcessing ?? this.isProcessing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      pendingImagePath: clearPending ? null : (pendingImagePath ?? this.pendingImagePath),
      pendingImageBytes:
          clearPending ? null : (pendingImageBytes ?? this.pendingImageBytes),
      extractedText: clearPending ? null : (extractedText ?? this.extractedText),
      amountResult: clearPending ? null : (amountResult ?? this.amountResult),
      categoryResult: clearPending ? null : (categoryResult ?? this.categoryResult),
      expenses: expenses ?? this.expenses,
      selectedDay: selectedDay ?? this.selectedDay,
    );
  }
}
