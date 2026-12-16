class BudgetModel {
  final String id;
  final String userId;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;
  final double limit;
  final int month;
  final int year;

  BudgetModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.limit,
    required this.month,
    required this.year,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    final category = json['categoryId'];
    final bool isPopulated = category is Map<String, dynamic>;

    return BudgetModel(
      id: json['_id'] ?? '',
      userId: json['userId'] ?? '',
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
      limit: (json['limit'] as num).toDouble(),
      month: (json['month'] as num).toInt(),
      year: (json['year'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'categoryId': categoryId,
      'limit': limit,
      'month': month,
      'year': year,
    };
  }
}
