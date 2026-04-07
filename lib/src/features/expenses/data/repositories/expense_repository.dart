import '../../domain/entities/expense.dart';
import '../storage/expense_local_store.dart';

class ExpenseRepository {
  ExpenseRepository(this._localStore);

  final ExpenseLocalStore _localStore;

  Future<List<ExpenseRecord>> fetchAll() {
    return _localStore.readAll();
  }

  Future<void> save(ExpenseRecord record) {
    return _localStore.upsert(record);
  }

  Future<void> remove(String id) {
    return _localStore.delete(id);
  }
}
