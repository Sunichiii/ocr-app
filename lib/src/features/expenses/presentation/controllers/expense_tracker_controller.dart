import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../ocr/domain/usecases/process_image_usecase.dart';
import '../../../ocr/presentation/controllers/providers.dart';
import '../../data/repositories/expense_repository.dart';
import '../../domain/entities/expense.dart';
import '../../domain/services/amount_detection.dart';
import '../../domain/services/expense_categorizer.dart';
import 'expense_providers.dart';
import 'expense_tracker_state.dart';

class ExpenseTrackerController extends Notifier<ExpenseTrackerState> {
  late final ProcessImageUseCase _processImageUseCase;
  late final ExpenseRepository _repository;
  late final AmountDetector _amountDetector;
  late final ExpenseCategorizer _categorizer;
  late final ImagePicker _imagePicker;

  @override
  ExpenseTrackerState build() {
    _processImageUseCase = ref.read(processImageUseCaseProvider);
    _repository = ref.read(expenseRepositoryProvider);
    _amountDetector = ref.read(amountDetectorProvider);
    _categorizer = ref.read(expenseCategorizerProvider);
    _imagePicker = ImagePicker();

    Future<void>.microtask(loadExpenses);
    return ExpenseTrackerState(selectedDay: DateTime.now());
  }

  Future<void> loadExpenses() async {
    final List<ExpenseRecord> all = await _repository.fetchAll();
    state = state.copyWith(expenses: all);
  }

  Future<void> pickFromGallery() async {
    if (!kIsWeb) {
      final PermissionStatus status = await Permission.photos.request();
      final PermissionStatus storageStatus = await Permission.storage.request();
      if (!status.isGranted && !storageStatus.isGranted) {
        state = state.copyWith(errorMessage: 'Gallery permission denied.');
        return;
      }
    }

    final XFile? file = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (file == null) {
      return;
    }
    await _processSelectedFile(file);
  }

  Future<void> captureFromCamera() async {
    if (!kIsWeb) {
      final PermissionStatus status = await Permission.camera.request();
      if (!status.isGranted) {
        state = state.copyWith(errorMessage: 'Camera permission denied.');
        return;
      }
    }

    final XFile? file = await _imagePicker.pickImage(source: ImageSource.camera);
    if (file == null) {
      return;
    }
    await _processSelectedFile(file);
  }

  Future<void> _processSelectedFile(XFile file) async {
    state = state.copyWith(
      isProcessing: true,
      clearError: true,
      clearPending: true,
    );

    try {
      final Uint8List imageBytes = await file.readAsBytes();

      if (kIsWeb) {
        state = state.copyWith(
          isProcessing: false,
          pendingImageBytes: imageBytes,
          pendingImagePath: null,
          errorMessage:
              'OCR on web is not available in this build. Paste OCR text manually below.',
        );
        return;
      }

      final String imagePath = file.path;
      final result = await _processImageUseCase(imagePath);
      final String fullText = result.fullText.trim();
      _applyExtractedText(
        text: fullText,
        imagePath: imagePath,
        imageBytes: imageBytes,
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'OCR failed: $e',
      );
    }
  }

  void analyzeManualText(String text) {
    _applyExtractedText(
      text: text.trim(),
      imagePath: state.pendingImagePath,
      imageBytes: state.pendingImageBytes,
    );
  }

  Future<void> saveDetectedExpense({
    required double amount,
    required ExpenseCategory category,
    String? extractedText,
  }) async {
    final DateTime now = DateTime.now();
    final ExpenseRecord record = ExpenseRecord(
      id: now.microsecondsSinceEpoch.toString(),
      amount: amount,
      category: category,
      createdAt: now,
      extractedText: extractedText ?? state.extractedText,
      imagePath: state.pendingImagePath,
    );

    await _repository.save(record);
    final List<ExpenseRecord> all = await _repository.fetchAll();

    state = state.copyWith(
      expenses: all,
      clearPending: true,
      clearError: true,
    );
  }

  Future<void> deleteExpense(String id) async {
    await _repository.remove(id);
    final List<ExpenseRecord> all = await _repository.fetchAll();
    state = state.copyWith(expenses: all);
  }

  void selectDay(DateTime day) {
    state = state.copyWith(selectedDay: DateTime(day.year, day.month, day.day));
  }

  void clearDraft() {
    state = state.copyWith(clearPending: true, clearError: true, isProcessing: false);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void _applyExtractedText({
    required String text,
    required String? imagePath,
    required Uint8List? imageBytes,
  }) {
    final String normalizedText = text.trim();
    final AmountDetectionResult amountResult =
        _amountDetector.detectFinalTotal(normalizedText);
    final CategoryDetectionResult categoryResult =
        _categorizer.detect(normalizedText);

    state = state.copyWith(
      isProcessing: false,
      pendingImagePath: imagePath,
      pendingImageBytes: imageBytes,
      extractedText: normalizedText,
      amountResult: amountResult,
      categoryResult: categoryResult,
      clearError: normalizedText.isNotEmpty,
      errorMessage: normalizedText.isEmpty
          ? 'No text extracted. You can paste/edit text manually and retry analysis.'
          : state.errorMessage,
    );
  }
}
