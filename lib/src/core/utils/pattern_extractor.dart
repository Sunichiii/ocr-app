import 'package:flutter/foundation.dart';
import '../../features/ocr/domain/entities/ocr_entities.dart';

Future<List<DetectedPatternEntity>> extractPatterns(String text) async {
  final List<Map<String, String>> raw = await compute(
    _extractPatternsCompute,
    text,
  );
  return raw
      .map(
        (Map<String, String> item) => DetectedPatternEntity(
          type: PatternType.values.firstWhere(
            (PatternType e) => e.name == item['type'],
            orElse: () => PatternType.url,
          ),
          value: item['value'] ?? '',
        ),
      )
      .where((DetectedPatternEntity e) => e.value.isNotEmpty)
      .toList();
}

List<Map<String, String>> _extractPatternsCompute(String text) {
  final Set<String> phones = RegExp(
    r'\+?\d[\d\s().-]{7,}\d',
    multiLine: true,
  ).allMatches(text).map((RegExpMatch m) => m.group(0)!.trim()).toSet();

  final Set<String> emails = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
    multiLine: true,
  ).allMatches(text).map((RegExpMatch m) => m.group(0)!.trim()).toSet();

  final Set<String> urls = RegExp(
    r'(https?:\/\/[^\s]+)|(www\.[^\s]+)',
    multiLine: true,
  ).allMatches(text).map((RegExpMatch m) => m.group(0)!.trim()).toSet();

  final List<Map<String, String>> out = <Map<String, String>>[];
  for (final String phone in phones) {
    out.add(<String, String>{'type': PatternType.phone.name, 'value': phone});
  }
  for (final String email in emails) {
    out.add(<String, String>{'type': PatternType.email.name, 'value': email});
  }
  for (final String url in urls) {
    out.add(<String, String>{'type': PatternType.url.name, 'value': url});
  }
  return out;
}
