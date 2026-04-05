import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/camera_input_image_mapper.dart';
import '../controllers/providers.dart';

class RealtimeOcrPage extends ConsumerStatefulWidget {
  const RealtimeOcrPage({super.key});

  @override
  ConsumerState<RealtimeOcrPage> createState() => _RealtimeOcrPageState();
}

class _RealtimeOcrPageState extends ConsumerState<RealtimeOcrPage> {
  CameraController? _cameraController;
  DateTime _lastFrameTime = DateTime.fromMillisecondsSinceEpoch(0);
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    try {
      final List<CameraDescription> cameras = await ref.read(
        availableCamerasProvider.future,
      );
      if (cameras.isEmpty) {
        throw Exception('No camera found.');
      }

      final CameraDescription camera = cameras.first;
      final CameraController controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );

      await controller.initialize();

      final CameraInputImageMapper mapper = ref.read(
        cameraInputImageMapperProvider,
      );

      await controller.startImageStream((CameraImage image) {
        final DateTime now = DateTime.now();
        if (now.difference(_lastFrameTime).inMilliseconds < 750) {
          return;
        }
        _lastFrameTime = now;

        final inputImage = mapper.toInputImage(image, camera);
        if (inputImage == null) return;
        ref
            .read(ocrControllerProvider.notifier)
            .processRealtimeFrame(inputImage);
      });

      if (!mounted) return;
      setState(() {
        _cameraController = controller;
        _isInitializing = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isInitializing = false);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ocrControllerProvider);

    if (_isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Center(child: Text('Camera unavailable.'));
    }

    return Stack(
      children: <Widget>[
        Positioned.fill(child: CameraPreview(_cameraController!)),
        Positioned(
          left: 12,
          right: 12,
          bottom: 18,
          child: Card(
            color: Colors.black.withValues(alpha: 0.66),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                state.result?.fullText.trim().isNotEmpty == true
                    ? state.result!.fullText
                    : 'Point the camera at text to start live OCR.',
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
