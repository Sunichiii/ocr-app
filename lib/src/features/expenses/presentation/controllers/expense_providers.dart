import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/expense_repository.dart';
import '../../data/storage/expense_local_store.dart';
import '../../domain/services/amount_detection.dart';
import '../../domain/services/expense_categorizer.dart';
import 'expense_tracker_controller.dart';
import 'expense_tracker_state.dart';

final expenseLocalStoreProvider = Provider<ExpenseLocalStore>(
  (Ref ref) => const ExpenseLocalStore(),
);

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (Ref ref) => ExpenseRepository(ref.watch(expenseLocalStoreProvider)),
);

final amountDetectorProvider = Provider<AmountDetector>(
  (Ref ref) => const AmountDetector(),
);

final expenseCategorizerProvider = Provider<ExpenseCategorizer>(
  (Ref ref) => const ExpenseCategorizer(),
);

final expenseTrackerControllerProvider =
    NotifierProvider<ExpenseTrackerController, ExpenseTrackerState>(
  ExpenseTrackerController.new,
);
