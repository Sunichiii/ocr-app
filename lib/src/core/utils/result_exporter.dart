import 'dart:convert';
import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../features/ocr/domain/entities/ocr_entities.dart';

class ExportResult {
  const ExportResult({required this.path, required this.content});

  final String path;
  final String content;
}

class ResultExporter {
  Future<ExportResult> exportJson(OcrResultEntity result) async {
    final String filename = _buildFilename('json');
    final Directory dir = await getApplicationDocumentsDirectory();
    final String target = p.join(dir.path, filename);
    final String content = const JsonEncoder.withIndent(
      '  ',
    ).convert(result.toJson());
    final File file = File(target);
    await file.writeAsString(content);
    return ExportResult(path: target, content: content);
  }

  Future<ExportResult> exportPlainText(OcrResultEntity result) async {
    final String filename = _buildFilename('txt');
    final Directory dir = await getApplicationDocumentsDirectory();
    final String target = p.join(dir.path, filename);
    final String content = result.fullText;
    final File file = File(target);
    await file.writeAsString(content);
    return ExportResult(path: target, content: content);
  }

  String _buildFilename(String extension) {
    final String stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    return 'ocr_$stamp.$extension';
  }
}
