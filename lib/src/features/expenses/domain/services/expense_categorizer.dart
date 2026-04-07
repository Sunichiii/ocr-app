import '../entities/expense.dart';

class CategoryDetectionResult {
  const CategoryDetectionResult({
    required this.category,
    required this.confidence,
    required this.reason,
  });

  final ExpenseCategory category;
  final double confidence;
  final String reason;
}

class ExpenseCategorizer {
  const ExpenseCategorizer();

  static const Map<ExpenseCategory, List<String>> _categoryKeywords =
      <ExpenseCategory, List<String>>{
    ExpenseCategory.food: <String>[
      'restaurant',
      'cafe',
      'coffee',
      'burger',
      'pizza',
      'diner',
      'meal',
      'food',
      'zomato',
      'swiggy',
      'uber eats',
    ],
    ExpenseCategory.electricity: <String>[
      'electric',
      'electricity',
      'kwh',
      'meter',
      'utility',
      'power bill',
      'energy charge',
    ],
    ExpenseCategory.transport: <String>[
      'fuel',
      'petrol',
      'diesel',
      'taxi',
      'uber',
      'lyft',
      'metro',
      'bus',
      'train',
      'parking',
      'toll',
    ],
    ExpenseCategory.shopping: <String>[
      'mall',
      'store',
      'shop',
      'purchase',
      'amazon',
      'flipkart',
      'cloth',
      'fashion',
      'electronics',
    ],
    ExpenseCategory.groceries: <String>[
      'grocery',
      'supermarket',
      'mart',
      'fresh',
      'vegetable',
      'milk',
      'bakery',
    ],
    ExpenseCategory.healthcare: <String>[
      'pharmacy',
      'hospital',
      'clinic',
      'medicine',
      'medical',
      'diagnostic',
    ],
    ExpenseCategory.entertainment: <String>[
      'movie',
      'cinema',
      'theatre',
      'netflix',
      'spotify',
      'game',
      'concert',
    ],
  };

  CategoryDetectionResult detect(String text) {
    final String input = text.toLowerCase();
    ExpenseCategory bestCategory = ExpenseCategory.other;
    int bestScore = 0;

    for (final MapEntry<ExpenseCategory, List<String>> entry
        in _categoryKeywords.entries) {
      int score = 0;
      for (final String keyword in entry.value) {
        if (input.contains(keyword)) {
          score += 1;
        }
      }
      if (score > bestScore) {
        bestScore = score;
        bestCategory = entry.key;
      }
    }

    if (bestScore == 0) {
      return const CategoryDetectionResult(
        category: ExpenseCategory.other,
        confidence: 0.35,
        reason: 'No strong category keyword found.',
      );
    }

    final double confidence = (bestScore / 4).clamp(0.4, 0.95);
    return CategoryDetectionResult(
      category: bestCategory,
      confidence: confidence,
      reason: 'Category inferred from receipt keywords.',
    );
  }
}
