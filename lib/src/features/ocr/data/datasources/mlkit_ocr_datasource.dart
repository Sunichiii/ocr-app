import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../../core/utils/pattern_extractor.dart';
import '../../domain/entities/ocr_entities.dart';
import '../models/ocr_result_model.dart';

class MlkitOcrDataSource {
  MlkitOcrDataSource()
      : _recognizer = TextRecognizer(script: TextRecognitionScript.latin),
        _documentScanner = DocumentScanner(
          options: DocumentScannerOptions(
            documentFormats: <DocumentFormat>{DocumentFormat.jpeg, DocumentFormat.pdf},
            pageLimit: 5,
            mode: ScannerMode.full,
            isGalleryImport: true,
          ),
        );

  final TextRecognizer _recognizer;
  final DocumentScanner _documentScanner;

  Future<OcrResultEntity> processImagePath(String imagePath) async {
    final InputImage inputImage = InputImage.fromFilePath(imagePath);
    return processInputImage(inputImage);
  }

  Future<OcrResultEntity> processInputImage(InputImage inputImage) async {
    final RecognizedText recognizedText = await _recognizer.processImage(inputImage);
    final List<DetectedPatternEntity> patterns = await extractPatterns(recognizedText.text);
    return OcrResultModel.fromRecognizedText(
      recognizedText: recognizedText,
      patterns: patterns,
    );
  }

  Future<List<String>> scanDocumentAndGetImages() async {
    final DocumentScanningResult result = await _documentScanner.scanDocument();
    return result.images ?? <String>[];
  }

  Future<void> close() async {
    await _recognizer.close();
    await _documentScanner.close();
  }
}
