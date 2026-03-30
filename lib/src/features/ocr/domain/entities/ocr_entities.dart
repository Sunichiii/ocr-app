class BoundingBox {
  const BoundingBox({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double right;
  final double bottom;

  double get width => right - left;
  double get height => bottom - top;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'left': left,
        'top': top,
        'right': right,
        'bottom': bottom,
      };
}

class OcrElementEntity {
  const OcrElementEntity({required this.text, required this.boundingBox});

  final String text;
  final BoundingBox boundingBox;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'text': text,
        'boundingBox': boundingBox.toJson(),
      };
}

class OcrLineEntity {
  const OcrLineEntity({
    required this.text,
    required this.boundingBox,
    required this.elements,
  });

  final String text;
  final BoundingBox boundingBox;
  final List<OcrElementEntity> elements;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'text': text,
        'boundingBox': boundingBox.toJson(),
        'elements': elements.map((OcrElementEntity e) => e.toJson()).toList(),
      };
}

class OcrBlockEntity {
  const OcrBlockEntity({
    required this.text,
    required this.boundingBox,
    required this.lines,
  });

  final String text;
  final BoundingBox boundingBox;
  final List<OcrLineEntity> lines;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'text': text,
        'boundingBox': boundingBox.toJson(),
        'lines': lines.map((OcrLineEntity l) => l.toJson()).toList(),
      };
}

enum PatternType { phone, email, url }

class DetectedPatternEntity {
  const DetectedPatternEntity({required this.type, required this.value});

  final PatternType type;
  final String value;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'type': type.name,
        'value': value,
      };
}

class OcrResultEntity {
  const OcrResultEntity({
    required this.fullText,
    required this.blocks,
    required this.patterns,
  });

  final String fullText;
  final List<OcrBlockEntity> blocks;
  final List<DetectedPatternEntity> patterns;

  bool get isEmpty => fullText.trim().isEmpty;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fullText': fullText,
        'blocks': blocks.map((OcrBlockEntity b) => b.toJson()).toList(),
        'patterns': patterns.map((DetectedPatternEntity p) => p.toJson()).toList(),
      };
}
