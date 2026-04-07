import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../domain/entities/expense.dart';
import '../controllers/expense_providers.dart';
import '../controllers/expense_tracker_controller.dart';
import '../controllers/expense_tracker_state.dart';

class ExpenseTrackerPage extends ConsumerWidget {
  const ExpenseTrackerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ExpenseTrackerState state = ref.watch(expenseTrackerControllerProvider);
    final ExpenseTrackerController controller =
        ref.read(expenseTrackerControllerProvider.notifier);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Smart Expense Tracker'),
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(icon: Icon(Icons.dashboard), text: 'Dashboard'),
              Tab(icon: Icon(Icons.calendar_month), text: 'Calendar'),
              Tab(icon: Icon(Icons.receipt_long), text: 'Expenses'),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            _DashboardTab(state: state, controller: controller),
            _CalendarTab(state: state, controller: controller),
            _ExpenseListTab(state: state, controller: controller),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab({required this.state, required this.controller});

  final ExpenseTrackerState state;
  final ExpenseTrackerController controller;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final double todayTotal = _sumForDay(state.expenses, now);
    final double weekTotal = _sumForWeek(state.expenses, now);
    final double monthTotal = _sumForMonth(state.expenses, now);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              _SummaryCard(title: 'Today', value: todayTotal),
              _SummaryCard(title: 'This Week', value: weekTotal),
              _SummaryCard(title: 'This Month', value: monthTotal),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              FilledButton.icon(
                onPressed: state.isProcessing ? null : controller.captureFromCamera,
                icon: const Icon(Icons.photo_camera),
                label: const Text('Capture Bill'),
              ),
              FilledButton.icon(
                onPressed: state.isProcessing ? null : controller.pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Upload Receipt'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.errorMessage != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                title: Text(state.errorMessage!),
                trailing: IconButton(
                  onPressed: controller.clearError,
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          if (state.isProcessing)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (state.pendingImageBytes != null || state.pendingImagePath != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _PreviewImage(
                  imageBytes: state.pendingImageBytes,
                  imagePath: state.pendingImagePath,
                ),
              ),
            ),
          if (state.extractedText != null)
            _DraftExpenseCard(state: state, controller: controller),
        ],
      ),
    );
  }
}

class _DraftExpenseCard extends StatefulWidget {
  const _DraftExpenseCard({required this.state, required this.controller});

  final ExpenseTrackerState state;
  final ExpenseTrackerController controller;

  @override
  State<_DraftExpenseCard> createState() => _DraftExpenseCardState();
}

class _DraftExpenseCardState extends State<_DraftExpenseCard> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.state.extractedText ?? '');
  }

  @override
  void didUpdateWidget(covariant _DraftExpenseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.extractedText != widget.state.extractedText) {
      _textController.text = widget.state.extractedText ?? '';
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double? detectedAmount = widget.state.amountResult?.amount;
    final ExpenseCategory detectedCategory =
        widget.state.categoryResult?.category ?? ExpenseCategory.other;

    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('OCR Draft', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            if (detectedAmount != null)
              Text(
                'Detected total: ${_currency(detectedAmount)}',
                style: Theme.of(context).textTheme.titleMedium,
              )
            else
              const Text('Detected total: Not found'),
            const SizedBox(height: 4),
            Text('Detected category: ${detectedCategory.label}'),
            const SizedBox(height: 4),
            Text(
              widget.state.amountResult?.reason ?? 'Manual review recommended.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              minLines: 5,
              maxLines: 9,
              decoration: const InputDecoration(
                labelText: 'Extracted text',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: () {
                    widget.controller.analyzeManualText(_textController.text);
                  },
                  icon: const Icon(Icons.analytics),
                  label: const Text('Re-analyze Text'),
                ),
                FilledButton.icon(
                  onPressed: () async {
                    await _openSaveDialog(
                      context: context,
                      initialAmount: detectedAmount,
                      initialCategory: detectedCategory,
                      extractedText: _textController.text,
                      controller: widget.controller,
                    );
                  },
                  icon: const Icon(Icons.save),
                  label: const Text('Save Expense'),
                ),
                TextButton.icon(
                  onPressed: widget.controller.clearDraft,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Discard Draft'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSaveDialog({
    required BuildContext context,
    required double? initialAmount,
    required ExpenseCategory initialCategory,
    required String extractedText,
    required ExpenseTrackerController controller,
  }) async {
    final TextEditingController amountController = TextEditingController(
      text: initialAmount?.toStringAsFixed(2) ?? '',
    );
    ExpenseCategory category = initialCategory;

    final bool? shouldSave = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setModalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Confirm Expense', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ExpenseCategory>(
                    initialValue: category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: ExpenseCategory.values
                        .map(
                          (ExpenseCategory item) => DropdownMenuItem<ExpenseCategory>(
                            value: item,
                            child: Text(item.label),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (ExpenseCategory? value) {
                      if (value == null) {
                        return;
                      }
                      setModalState(() {
                        category = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Save'),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    if (shouldSave != true || !context.mounted) {
      return;
    }

    final double? amount = double.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount before saving.')),
      );
      return;
    }

    await controller.saveDetectedExpense(
      amount: amount,
      category: category,
      extractedText: extractedText,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense saved.')),
      );
    }
  }
}

class _CalendarTab extends StatelessWidget {
  const _CalendarTab({required this.state, required this.controller});

  final ExpenseTrackerState state;
  final ExpenseTrackerController controller;

  @override
  Widget build(BuildContext context) {
    final DateTime selected =
        state.selectedDay ?? DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final List<ExpenseRecord> selectedDayExpenses = _expensesForDay(state.expenses, selected);
    final double selectedDayTotal =
        selectedDayExpenses.fold<double>(0, (double sum, ExpenseRecord item) => sum + item.amount);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TableCalendar<ExpenseRecord>(
            firstDay: DateTime.utc(2022, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: selected,
            selectedDayPredicate: (DateTime day) => isSameDay(day, selected),
            eventLoader: (DateTime day) => _expensesForDay(state.expenses, day),
            onDaySelected: (DateTime selectedDay, DateTime _) {
              controller.selectDay(selectedDay);
            },
            calendarStyle: CalendarStyle(
              markerDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${DateFormat('EEE, dd MMM yyyy').format(selected)} total: ${_currency(selectedDayTotal)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: selectedDayExpenses.isEmpty
                ? const Center(child: Text('No expenses for this day.'))
                : ListView.builder(
                    itemCount: selectedDayExpenses.length,
                    itemBuilder: (BuildContext context, int index) {
                      final ExpenseRecord record = selectedDayExpenses[index];
                      return _ExpenseTile(record: record, controller: controller);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseListTab extends StatelessWidget {
  const _ExpenseListTab({required this.state, required this.controller});

  final ExpenseTrackerState state;
  final ExpenseTrackerController controller;

  @override
  Widget build(BuildContext context) {
    if (state.expenses.isEmpty) {
      return const Center(child: Text('No expenses recorded yet.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: state.expenses.length,
      itemBuilder: (BuildContext context, int index) {
        final ExpenseRecord record = state.expenses[index];
        return _ExpenseTile(record: record, controller: controller);
      },
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.record, required this.controller});

  final ExpenseRecord record;
  final ExpenseTrackerController controller;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        title: Text(_currency(record.amount)),
        subtitle: Text(
          '${record.category.label} • ${DateFormat('dd MMM yyyy, hh:mm a').format(record.createdAt)}',
        ),
        trailing: IconButton(
          onPressed: () => controller.deleteExpense(record.id),
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.title, required this.value});

  final String title;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF124559), Color(0xFF598392)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            _currency(value),
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _PreviewImage extends StatelessWidget {
  const _PreviewImage({required this.imageBytes, required this.imagePath});

  final Uint8List? imageBytes;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    if (imageBytes != null) {
      return Image.memory(imageBytes!, height: 180, width: double.infinity, fit: BoxFit.cover);
    }
    return Container(
      height: 120,
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: const Text('Image preview unavailable.'),
    );
  }
}

String _currency(double value) {
  return NumberFormat.currency(symbol: 'Nrs ', decimalDigits: 2).format(value);
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

List<ExpenseRecord> _expensesForDay(List<ExpenseRecord> expenses, DateTime day) {
  return expenses.where((ExpenseRecord record) => _isSameDay(record.createdAt, day)).toList();
}

double _sumForDay(List<ExpenseRecord> expenses, DateTime day) {
  return expenses
      .where((ExpenseRecord record) => _isSameDay(record.createdAt, day))
      .fold<double>(0, (double sum, ExpenseRecord record) => sum + record.amount);
}

double _sumForWeek(List<ExpenseRecord> expenses, DateTime now) {
  final int weekday = now.weekday;
  final DateTime start = DateTime(now.year, now.month, now.day)
      .subtract(Duration(days: weekday - 1));
  final DateTime end = start.add(const Duration(days: 7));

  return expenses
      .where((ExpenseRecord record) {
        return !record.createdAt.isBefore(start) && record.createdAt.isBefore(end);
      })
      .fold<double>(0, (double sum, ExpenseRecord record) => sum + record.amount);
}

double _sumForMonth(List<ExpenseRecord> expenses, DateTime now) {
  return expenses
      .where((ExpenseRecord record) {
        return record.createdAt.year == now.year && record.createdAt.month == now.month;
      })
      .fold<double>(0, (double sum, ExpenseRecord record) => sum + record.amount);
}
