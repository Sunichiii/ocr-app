import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/entities/ocr_entities.dart';

class OcrOverlayWidget extends StatelessWidget {
  const OcrOverlayWidget({
    super.key,
    required this.imagePath,
    required this.originalImageSize,
    required this.blocks,
    required this.onBlockTap,
  });

  final String imagePath;
  final Size originalImageSize;
  final List<OcrBlockEntity> blocks;
  final ValueChanged<OcrBlockEntity> onBlockTap;

  @override
  Widget build(BuildContext context) {
    final double aspectRatio = originalImageSize.width / originalImageSize.height;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double scaleX = constraints.maxWidth / originalImageSize.width;
          final double scaleY = constraints.maxHeight / originalImageSize.height;

          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Image.file(
                  File(imagePath),
                  fit: BoxFit.fill,
                ),
                for (final OcrBlockEntity block in blocks)
                  Positioned(
                    left: block.boundingBox.left * scaleX,
                    top: block.boundingBox.top * scaleY,
                    width: block.boundingBox.width * scaleX,
                    height: block.boundingBox.height * scaleY,
                    child: GestureDetector(
                      onTap: () => onBlockTap(block),
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.cyanAccent, width: 1.6),
                          color: Colors.cyanAccent.withValues(alpha: 0.12),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
