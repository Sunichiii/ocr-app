import 'package:camera/camera.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/result_exporter.dart';
import '../../../translation/data/free_translation_service.dart';
import '../../data/datasources/camera_input_image_mapper.dart';
import '../../data/datasources/mlkit_ocr_datasource.dart';
import '../../data/repositories/ocr_repository_impl.dart';
import '../../domain/usecases/process_image_usecase.dart';
import 'ocr_controller.dart';
import 'ocr_state.dart';

final mlkitDataSourceProvider = Provider<MlkitOcrDataSource>(
  (Ref ref) {
    final MlkitOcrDataSource source = MlkitOcrDataSource();
    ref.onDispose(source.close);
    return source;
  },
);

final ocrRepositoryProvider = Provider<OcrRepositoryImpl>(
  (Ref ref) {
    return OcrRepositoryImpl(ref.watch(mlkitDataSourceProvider));
  },
);

final processImageUseCaseProvider = Provider<ProcessImageUseCase>(
  (Ref ref) {
    return ProcessImageUseCase(ref.watch(ocrRepositoryProvider));
  },
);

final cameraInputImageMapperProvider = Provider<CameraInputImageMapper>(
  (Ref ref) => const CameraInputImageMapper(),
);

final translationServiceProvider = Provider<FreeTranslationService>(
  (Ref ref) {
    return FreeTranslationService(Connectivity());
  },
);

final resultExporterProvider = Provider<ResultExporter>(
  (Ref ref) => ResultExporter(),
);

final availableCamerasProvider = FutureProvider<List<CameraDescription>>(
  (Ref ref) {
    return availableCameras();
  },
);

final ocrControllerProvider = NotifierProvider<OcrController, OcrState>(
  OcrController.new,
);
