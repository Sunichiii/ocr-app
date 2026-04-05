import '../../domain/entities/ocr_entities.dart';

class OcrState {
  const OcrState({
    this.imagePath,
    this.result,
    this.isProcessing = false,
    this.isRealtimeProcessing = false,
    this.errorMessage,
    this.translatedText,
    this.targetLanguage = 'es',
    this.exportPath,
    this.selectedBlockText,
  });

  final String? imagePath;
  final OcrResultEntity? result;
  final bool isProcessing;
  final bool isRealtimeProcessing;
  final String? errorMessage;
  final String? translatedText;
  final String targetLanguage;
  final String? exportPath;
  final String? selectedBlockText;

  OcrState copyWith({
    String? imagePath,
    OcrResultEntity? result,
    bool? isProcessing,
    bool? isRealtimeProcessing,
    String? errorMessage,
    bool clearError = false,
    String? translatedText,
    bool clearTranslated = false,
    String? targetLanguage,
    String? exportPath,
    String? selectedBlockText,
  }) {
    return OcrState(
      imagePath: imagePath ?? this.imagePath,
      result: result ?? this.result,
      isProcessing: isProcessing ?? this.isProcessing,
      isRealtimeProcessing: isRealtimeProcessing ?? this.isRealtimeProcessing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      translatedText: clearTranslated
          ? null
          : (translatedText ?? this.translatedText),
      targetLanguage: targetLanguage ?? this.targetLanguage,
      exportPath: exportPath ?? this.exportPath,
      selectedBlockText: selectedBlockText ?? this.selectedBlockText,
    );
  }
}
