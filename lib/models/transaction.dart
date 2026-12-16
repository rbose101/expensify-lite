class TransactionModel {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final String type; // 'income' or 'expense'
  final DateTime date;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;
  final String? note;

  TransactionModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.date,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    this.note,
  });

  // Converts JSON from Node.js API into a Dart object
  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final category = json['categoryId'];
    final bool isPopulated = category is Map<String, dynamic>;

    return TransactionModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
      title: json['title'] ?? '',
      amount: (json['amount'] as num).toDouble(),
      type: json['type'] ?? 'expense',
      date: DateTime.parse(json['date']),
      categoryId: isPopulated
          ? (category['_id'] ?? '')
          : (category?.toString() ?? ''),
      categoryName: isPopulated
          ? (category['name'] ?? 'Uncategorized')
          : 'Uncategorized',
      categoryIcon: isPopulated
          ? (category['iconName'] ?? 'category')
          : 'category',
      categoryColor: isPopulated
          ? (category['colorHex'] ?? '#888888')
          : '#888888',
      note: json['note'],
    );
  }

  // Converts Dart object back to JSON when sending POST/PATCH requests
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'title': title,
      'amount': amount,
      'type': type,
      'date': date.toIso8601String(),
      'categoryId': categoryId,
      if (note != null) 'note': note,
    };
  }
}
