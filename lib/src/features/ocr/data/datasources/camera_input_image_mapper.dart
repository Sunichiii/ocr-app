import 'dart:io';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class CameraInputImageMapper {
  const CameraInputImageMapper();

  InputImage? toInputImage(CameraImage image, CameraDescription camera) {
    final InputImageRotation? rotation = _rotationFromSensor(camera.sensorOrientation);
    if (rotation == null) {
      return null;
    }

    final InputImageFormat? format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) {
      return null;
    }

    if (Platform.isAndroid && image.planes.length != 1) {
      return null;
    }

    if (Platform.isIOS && image.format.group != ImageFormatGroup.bgra8888) {
      return null;
    }

    final Uint8List bytes = _concatenatePlanes(image.planes);
    final Size size = Size(image.width.toDouble(), image.height.toDouble());

    final InputImageMetadata metadata = InputImageMetadata(
      size: size,
      rotation: rotation,
      format: format,
      bytesPerRow: image.planes.first.bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }

  InputImageRotation? _rotationFromSensor(int sensorOrientation) {
    return InputImageRotationValue.fromRawValue(sensorOrientation);
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
  }
}
