import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../domain/entities/ocr_entities.dart';

class OcrResultModel extends OcrResultEntity {
  const OcrResultModel({
    required super.fullText,
    required super.blocks,
    required super.patterns,
  });

  factory OcrResultModel.fromRecognizedText({
    required RecognizedText recognizedText,
    required List<DetectedPatternEntity> patterns,
  }) {
    final List<OcrBlockEntity> blocks = recognizedText.blocks
        .map(
          (TextBlock block) => OcrBlockEntity(
            text: block.text,
            boundingBox: _fromRect(block.boundingBox),
            lines: block.lines
                .map(
                  (TextLine line) => OcrLineEntity(
                    text: line.text,
                    boundingBox: _fromRect(line.boundingBox),
                    elements: line.elements
                        .map(
                          (TextElement element) => OcrElementEntity(
                            text: element.text,
                            boundingBox: _fromRect(element.boundingBox),
                          ),
                        )
                        .toList(),
                  ),
                )
                .toList(),
          ),
        )
        .toList();

    return OcrResultModel(
      fullText: recognizedText.text,
      blocks: blocks,
      patterns: patterns,
    );
  }

  static BoundingBox _fromRect(Rect? rect) {
    if (rect == null) {
      return const BoundingBox(left: 0, top: 0, right: 0, bottom: 0);
    }
    return BoundingBox(
      left: rect.left,
      top: rect.top,
      right: rect.right,
      bottom: rect.bottom,
    );
  }
}
