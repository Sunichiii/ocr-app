class AmountCandidate {
  const AmountCandidate({
    required this.value,
    required this.line,
    required this.score,
  });

  final double value;
  final String line;
  final double score;
}

class AmountDetectionResult {
  const AmountDetectionResult({
    required this.amount,
    required this.confidence,
    required this.reason,
    required this.candidates,
  });

  final double? amount;
  final double confidence;
  final String reason;
  final List<AmountCandidate> candidates;

  bool get hasAmount => amount != null;
}

class AmountDetector {
  const AmountDetector();

  static final RegExp _moneyRegex = RegExp(
    r'(?:(?:rs\.?|inr|usd|eur|gbp|\$|£|€)\s*)?(\d{1,3}(?:[,\s]\d{3})*(?:\.\d{1,2})|\d+(?:\.\d{1,2})?)',
    caseSensitive: false,
  );

  static const List<String> _positiveKeywords = <String>[
    'grand total',
    'total amount',
    'amount due',
    'total due',
    'net payable',
    'balance due',
    'to pay',
    'payable',
    'total',
  ];

  static const List<String> _negativeKeywords = <String>[
    'subtotal',
    'sub total',
    'tax',
    'vat',
    'cgst',
    'sgst',
    'discount',
    'change',
    'cash',
    'tip',
    'item',
    'qty',
    'quantity',
    'price',
    'rate',
  ];

  AmountDetectionResult detectFinalTotal(String text) {
    final List<String> lines = text
        .split(RegExp(r'\r?\n'))
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      return const AmountDetectionResult(
        amount: null,
        confidence: 0,
        reason: 'No OCR text found.',
        candidates: <AmountCandidate>[],
      );
    }

    final List<AmountCandidate> candidates = <AmountCandidate>[];

    for (int i = 0; i < lines.length; i++) {
      final String line = lines[i];
      final String lowerLine = line.toLowerCase();
      final bool hasPositiveKeyword = _containsAny(lowerLine, _positiveKeywords);
      final bool hasNegativeKeyword = _containsAny(lowerLine, _negativeKeywords);
      final bool nearPositiveKeyword = _isNearPositiveKeyword(lines, i);

      final Iterable<Match> matches = _moneyRegex.allMatches(line);
      for (final Match match in matches) {
        final String? rawAmount = match.group(1);
        if (rawAmount == null) {
          continue;
        }

        final double? parsed = _parseAmount(rawAmount);
        if (parsed == null || parsed <= 0.49) {
          continue;
        }

        double score = 20;
        if (hasPositiveKeyword) {
          score += 85;
        }
        if (nearPositiveKeyword) {
          score += 35;
        }
        if (hasNegativeKeyword) {
          score -= 70;
        }
        score += parsed / 100;

        candidates.add(
          AmountCandidate(
            value: parsed,
            line: line,
            score: score,
          ),
        );
      }
    }

    if (candidates.isEmpty) {
      return const AmountDetectionResult(
        amount: null,
        confidence: 0,
        reason: 'No amount-like values detected.',
        candidates: <AmountCandidate>[],
      );
    }

    candidates.sort((AmountCandidate a, AmountCandidate b) {
      final int scoreOrder = b.score.compareTo(a.score);
      if (scoreOrder != 0) {
        return scoreOrder;
      }
      return b.value.compareTo(a.value);
    });

    final AmountCandidate best = candidates.first;
    final double confidence = _normalizeConfidence(best.score);
    final String reason = confidence >= 0.75
        ? 'Detected from a high-confidence total line.'
        : 'Detected from best numeric candidate. Please review before saving.';

    return AmountDetectionResult(
      amount: best.value,
      confidence: confidence,
      reason: reason,
      candidates: candidates.take(6).toList(),
    );
  }

  bool _containsAny(String source, List<String> needles) {
    for (final String keyword in needles) {
      if (source.contains(keyword)) {
        return true;
      }
    }
    return false;
  }

  bool _isNearPositiveKeyword(List<String> lines, int currentIndex) {
    final int from = (currentIndex - 1).clamp(0, lines.length - 1);
    final int to = (currentIndex + 1).clamp(0, lines.length - 1);
    for (int i = from; i <= to; i++) {
      if (i == currentIndex) {
        continue;
      }
      if (_containsAny(lines[i].toLowerCase(), _positiveKeywords)) {
        return true;
      }
    }
    return false;
  }

  double? _parseAmount(String raw) {
    final String normalized = raw.replaceAll(',', '').replaceAll(' ', '');
    return double.tryParse(normalized);
  }

  double _normalizeConfidence(double score) {
    if (score <= 0) {
      return 0;
    }
    final double normalized = score / 120;
    return normalized.clamp(0, 1);
  }
}
