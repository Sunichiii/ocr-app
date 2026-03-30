import 'package:flutter/material.dart';

import '../../domain/entities/ocr_entities.dart';

class StructuredResultWidget extends StatelessWidget {
  const StructuredResultWidget({
    super.key,
    required this.result,
    required this.onBlockTap,
  });

  final OcrResultEntity result;
  final ValueChanged<String> onBlockTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        ExpansionTile(
          title: const Text('Blocks'),
          children: result.blocks
              .map(
                (OcrBlockEntity block) => ListTile(
                  title: Text(block.text),
                  trailing: IconButton(
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () => onBlockTap(block.text),
                  ),
                ),
              )
              .toList(),
        ),
        ExpansionTile(
          title: const Text('Lines'),
          children: result.blocks
              .expand((OcrBlockEntity block) => block.lines)
              .map((OcrLineEntity line) => ListTile(title: Text(line.text)))
              .toList(),
        ),
        ExpansionTile(
          title: const Text('Elements'),
          children: result.blocks
              .expand((OcrBlockEntity block) => block.lines)
              .expand((OcrLineEntity line) => line.elements)
              .map((OcrElementEntity element) => ListTile(title: Text(element.text)))
              .toList(),
        ),
      ],
    );
  }
}
