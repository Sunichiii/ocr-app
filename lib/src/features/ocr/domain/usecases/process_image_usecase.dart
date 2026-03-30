import '../entities/ocr_entities.dart';
import '../repositories/ocr_repository.dart';

class ProcessImageUseCase {
  ProcessImageUseCase(this._repository);

  final OcrRepository _repository;

  Future<OcrResultEntity> call(String imagePath) {
    return _repository.processImagePath(imagePath);
  }
}
