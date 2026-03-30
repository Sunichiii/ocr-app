import '../../domain/entities/ocr_entities.dart';
import '../../domain/repositories/ocr_repository.dart';
import '../datasources/mlkit_ocr_datasource.dart';

class OcrRepositoryImpl implements OcrRepository {
  OcrRepositoryImpl(this._dataSource);

  final MlkitOcrDataSource _dataSource;

  @override
  Future<OcrResultEntity> processImagePath(String imagePath) {
    return _dataSource.processImagePath(imagePath);
  }
}
