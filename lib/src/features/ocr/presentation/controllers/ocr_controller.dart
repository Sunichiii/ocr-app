import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/utils/result_exporter.dart';
import '../../../translation/data/free_translation_service.dart';
import '../../data/datasources/mlkit_ocr_datasource.dart';
import '../../domain/entities/ocr_entities.dart';
import '../../domain/usecases/process_image_usecase.dart';
import 'providers.dart';
import 'ocr_state.dart';

class OcrController extends Notifier<OcrState> {
  late final ProcessImageUseCase _processImageUseCase;
  late final MlkitOcrDataSource _mlkitOcrDataSource;
  late final FreeTranslationService _translationService;
  late final ResultExporter _resultExporter;
  late final ImagePicker _imagePicker;

  @override
  OcrState build() {
    _processImageUseCase = ref.read(processImageUseCaseProvider);
    _mlkitOcrDataSource = ref.read(mlkitDataSourceProvider);
    _translationService = ref.read(translationServiceProvider);
    _resultExporter = ref.read(resultExporterProvider);
    _imagePicker = ImagePicker();
    return const OcrState();
  }

  Future<void> pickFromGallery() async {
    final PermissionStatus status = await Permission.photos.request();
    if (!status.isGranted && !await Permission.storage.request().isGranted) {
      state = state.copyWith(
        errorMessage: 'Gallery permission denied.',
      );
      return;
    }

    final XFile? file = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    await processImage(file.path);
  }

  Future<void> captureFromCamera() async {
    final PermissionStatus status = await Permission.camera.request();
    if (!status.isGranted) {
      state = state.copyWith(errorMessage: 'Camera permission denied.');
      return;
    }

    final XFile? file = await _imagePicker.pickImage(source: ImageSource.camera);
    if (file == null) return;
    await processImage(file.path);
  }

  Future<void> scanDocument() async {
    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      final List<String> images = await _mlkitOcrDataSource.scanDocumentAndGetImages();
      if (images.isEmpty) {
        state = state.copyWith(
          isProcessing: false,
          errorMessage: 'No document pages were scanned.',
        );
        return;
      }
      await processImage(images.first);
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Document scan failed: $e',
      );
    }
  }

  Future<void> processImage(String imagePath) async {
    state = state.copyWith(
      imagePath: imagePath,
      isProcessing: true,
      clearError: true,
      clearTranslated: true,
      result: null,
      selectedBlockText: null,
      exportPath: null,
    );

    try {
      final OcrResultEntity result = await _processImageUseCase(imagePath);
      if (result.isEmpty) {
        state = state.copyWith(
          isProcessing: false,
          result: result,
          errorMessage: 'No text detected. Try clearer lighting or a sharper image.',
        );
        return;
      }
      state = state.copyWith(
        isProcessing: false,
        result: result,
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'OCR failed: $e',
      );
    }
  }

  Future<void> processRealtimeFrame(InputImage image) async {
    if (state.isRealtimeProcessing) return;

    state = state.copyWith(isRealtimeProcessing: true, clearError: true);
    try {
      final OcrResultEntity result = await _mlkitOcrDataSource.processInputImage(image);
      state = state.copyWith(
        isRealtimeProcessing: false,
        result: result,
      );
    } catch (e) {
      state = state.copyWith(
        isRealtimeProcessing: false,
        errorMessage: 'Real-time OCR error: $e',
      );
    }
  }

  Future<void> translateText() async {
    final String source = state.result?.fullText.trim() ?? '';
    if (source.isEmpty) {
      state = state.copyWith(errorMessage: 'No text available for translation.');
      return;
    }

    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      final String translated = await _translationService.translate(
        input: source,
        targetLanguage: state.targetLanguage,
      );
      state = state.copyWith(
        isProcessing: false,
        translatedText: translated,
      );
    } on TranslationException catch (e) {
      state = state.copyWith(isProcessing: false, errorMessage: e.message);
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        errorMessage: 'Translation failed: $e',
      );
    }
  }

  Future<void> exportAsJson() async {
    final OcrResultEntity? result = state.result;
    if (result == null) return;
    try {
      final ExportResult export = await _resultExporter.exportJson(result);
      state = state.copyWith(exportPath: export.path, clearError: true);
    } catch (e) {
      state = state.copyWith(errorMessage: 'JSON export failed: $e');
    }
  }

  Future<void> exportAsText() async {
    final OcrResultEntity? result = state.result;
    if (result == null) return;
    try {
      final ExportResult export = await _resultExporter.exportPlainText(result);
      state = state.copyWith(exportPath: export.path, clearError: true);
    } catch (e) {
      state = state.copyWith(errorMessage: 'Text export failed: $e');
    }
  }

  Future<void> copyBlockText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    state = state.copyWith(selectedBlockText: text);
  }

  void setTargetLanguage(String language) {
    state = state.copyWith(targetLanguage: language);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}
