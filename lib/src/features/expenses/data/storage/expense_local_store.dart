import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/expense.dart';
import 'expense_storage_schema.dart';

class ExpenseLocalStore {
  const ExpenseLocalStore();

  Future<List<ExpenseRecord>> readAll() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> rawItems =
        prefs.getStringList(ExpenseStorageSchema.collectionKey) ?? <String>[];

    final List<ExpenseRecord> records = <ExpenseRecord>[];
    for (final String raw in rawItems) {
      try {
        final Map<String, dynamic> json =
            jsonDecode(raw) as Map<String, dynamic>;
        records.add(ExpenseRecord.fromJson(json));
      } catch (_) {
        // Skip malformed records to keep app resilient to bad local state.
      }
    }

    records.sort((ExpenseRecord a, ExpenseRecord b) {
      return b.createdAt.compareTo(a.createdAt);
    });

    return records;
  }

  Future<void> upsert(ExpenseRecord record) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<ExpenseRecord> records = await readAll();

    final int existingIndex =
        records.indexWhere((ExpenseRecord item) => item.id == record.id);
    if (existingIndex >= 0) {
      records[existingIndex] = record;
    } else {
      records.add(record);
    }

    records.sort((ExpenseRecord a, ExpenseRecord b) {
      return b.createdAt.compareTo(a.createdAt);
    });

    await prefs.setStringList(
      ExpenseStorageSchema.collectionKey,
      records
          .map((ExpenseRecord item) => jsonEncode(item.toJson()))
          .toList(growable: false),
    );
  }

  Future<void> delete(String id) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<ExpenseRecord> records = await readAll();

    records.removeWhere((ExpenseRecord item) => item.id == id);
    await prefs.setStringList(
      ExpenseStorageSchema.collectionKey,
      records
          .map((ExpenseRecord item) => jsonEncode(item.toJson()))
          .toList(growable: false),
    );
  }
}
