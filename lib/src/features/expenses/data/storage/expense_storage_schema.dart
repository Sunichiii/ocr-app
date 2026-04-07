class ExpenseStorageSchema {
  const ExpenseStorageSchema._();

  // Logical schema for local expense persistence.
  static const String collectionKey = 'expenses_v1';

  static const String id = 'id';
  static const String amount = 'amount';
  static const String category = 'category';
  static const String extractedText = 'extractedText';
  static const String imagePath = 'imagePath';
  static const String createdAt = 'createdAt';
}
