import 'package:flutter/material.dart';

import '../../domain/entities/ocr_entities.dart';

class PatternListWidget extends StatelessWidget {
  const PatternListWidget({super.key, required this.patterns});

  final List<DetectedPatternEntity> patterns;

  @override
  Widget build(BuildContext context) {
    if (patterns.isEmpty) {
      return const Text('No phone numbers, emails, or URLs detected.');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: patterns
          .map(
            (DetectedPatternEntity p) => Chip(
              label: Text('${p.type.name.toUpperCase()}: ${p.value}'),
            ),
          )
          .toList(),
    );
  }
}
