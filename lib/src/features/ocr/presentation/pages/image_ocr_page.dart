import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../controllers/providers.dart';
import '../controllers/ocr_state.dart';
import '../../domain/entities/ocr_entities.dart';
import '../widgets/ocr_overlay_widget.dart';
import '../widgets/pattern_list_widget.dart';
import '../widgets/structured_result_widget.dart';

class ImageOcrPage extends ConsumerWidget {
  const ImageOcrPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OcrState state = ref.watch(ocrControllerProvider);
    final bool hasResult = state.result != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _ActionRow(
            onCamera: () =>
                ref.read(ocrControllerProvider.notifier).captureFromCamera(),
            onGallery: () =>
                ref.read(ocrControllerProvider.notifier).pickFromGallery(),
            onDocumentScan: () =>
                ref.read(ocrControllerProvider.notifier).scanDocument(),
          ),
          const SizedBox(height: 12),
          if (state.errorMessage != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                title: Text(state.errorMessage!),
                trailing: IconButton(
                  onPressed: () =>
                      ref.read(ocrControllerProvider.notifier).clearError(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          if (state.imagePath != null) ...<Widget>[
            const SizedBox(height: 8),
            FutureBuilder<Size>(
              future: _readImageSize(state.imagePath!),
              builder: (BuildContext context, AsyncSnapshot<Size> snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(height: 240, child: LoadingSkeleton());
                }
                return OcrOverlayWidget(
                  imagePath: state.imagePath!,
                  originalImageSize: snapshot.data!,
                  blocks: state.result?.blocks ?? const <OcrBlockEntity>[],
                  onBlockTap: (block) async {
                    await ref
                        .read(ocrControllerProvider.notifier)
                        .copyBlockText(block.text);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Block text copied.')),
                      );
                    }
                  },
                );
              },
            ),
          ],
          const SizedBox(height: 16),
          if (state.isProcessing) const LoadingSkeleton(),
          if (hasResult && !state.isProcessing) ...<Widget>[
            Text(
              'Extracted Text',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(state.result!.fullText),
            const Divider(height: 32),
            Text(
              'Detected Patterns',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            PatternListWidget(patterns: state.result!.patterns),
            const Divider(height: 32),
            Text(
              'Structured OCR Output',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            StructuredResultWidget(
              result: state.result!,
              onBlockTap: (String text) async {
                await ref
                    .read(ocrControllerProvider.notifier)
                    .copyBlockText(text);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Block text copied.')),
                  );
                }
              },
            ),
            const Divider(height: 32),
            Text('Translate', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: state.targetLanguage,
                    decoration: const InputDecoration(
                      labelText: 'Target language',
                      border: OutlineInputBorder(),
                    ),
                    items: AppConstants.translationLanguages
                        .map(
                          (String language) => DropdownMenuItem<String>(
                            value: language,
                            child: Text(language.toUpperCase()),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value == null) return;
                      ref
                          .read(ocrControllerProvider.notifier)
                          .setTargetLanguage(value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: state.isProcessing
                      ? null
                      : () => ref
                            .read(ocrControllerProvider.notifier)
                            .translateText(),
                  icon: const Icon(Icons.translate),
                  label: const Text('Translate'),
                ),
              ],
            ),
            if (state.translatedText != null) ...<Widget>[
              const SizedBox(height: 8),
              SelectableText(state.translatedText!),
            ],
            const Divider(height: 32),
            Row(
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(ocrControllerProvider.notifier).exportAsJson(),
                  icon: const Icon(Icons.data_object),
                  label: const Text('Export JSON'),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(ocrControllerProvider.notifier).exportAsText(),
                  icon: const Icon(Icons.text_fields),
                  label: const Text('Export Text'),
                ),
              ],
            ),
            if (state.exportPath != null) ...<Widget>[
              const SizedBox(height: 8),
              SelectableText('Saved: ${state.exportPath}'),
            ],
          ],
        ],
      ),
    );
  }

  Future<Size> _readImageSize(String imagePath) async {
    final Uint8List bytes = await File(imagePath).readAsBytes();
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    final ui.Image image = frameInfo.image;
    return Size(image.width.toDouble(), image.height.toDouble());
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.onCamera,
    required this.onGallery,
    required this.onDocumentScan,
  });

  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onDocumentScan;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        FilledButton.icon(
          onPressed: onCamera,
          icon: const Icon(Icons.photo_camera),
          label: const Text('Camera'),
        ),
        FilledButton.icon(
          onPressed: onGallery,
          icon: const Icon(Icons.photo_library),
          label: const Text('Gallery'),
        ),
        FilledButton.icon(
          onPressed: onDocumentScan,
          icon: const Icon(Icons.document_scanner),
          label: const Text('Scan Document'),
        ),
      ],
    );
  }
}
