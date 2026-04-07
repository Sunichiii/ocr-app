enum ExpenseCategory {
  food,
  electricity,
  transport,
  shopping,
  groceries,
  healthcare,
  entertainment,
  other,
}

extension ExpenseCategoryX on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.electricity:
        return 'Electricity';
      case ExpenseCategory.transport:
        return 'Transport';
      case ExpenseCategory.shopping:
        return 'Shopping';
      case ExpenseCategory.groceries:
        return 'Groceries';
      case ExpenseCategory.healthcare:
        return 'Healthcare';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  static ExpenseCategory fromName(String raw) {
    return ExpenseCategory.values.firstWhere(
      (ExpenseCategory category) => category.name == raw,
      orElse: () => ExpenseCategory.other,
    );
  }
}

class ExpenseRecord {
  const ExpenseRecord({
    required this.id,
    required this.amount,
    required this.category,
    required this.createdAt,
    this.extractedText,
    this.imagePath,
  });

  final String id;
  final double amount;
  final ExpenseCategory category;
  final DateTime createdAt;
  final String? extractedText;
  final String? imagePath;

  ExpenseRecord copyWith({
    String? id,
    double? amount,
    ExpenseCategory? category,
    DateTime? createdAt,
    String? extractedText,
    String? imagePath,
  }) {
    return ExpenseRecord(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      extractedText: extractedText ?? this.extractedText,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'amount': amount,
      'category': category.name,
      'createdAt': createdAt.toIso8601String(),
      'extractedText': extractedText,
      'imagePath': imagePath,
    };
  }

  static ExpenseRecord fromJson(Map<String, dynamic> json) {
    return ExpenseRecord(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: ExpenseCategoryX.fromName(json['category'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      extractedText: json['extractedText'] as String?,
      imagePath: json['imagePath'] as String?,
    );
  }
}
