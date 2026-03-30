import '../entities/ocr_entities.dart';

abstract class OcrRepository {
  Future<OcrResultEntity> processImagePath(String imagePath);
}
