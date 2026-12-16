class CategoryModel {
  final String id;
  final String? userId; // null for default system categories
  final String name;
  final String type; // 'income' or 'expense'
  final String iconName;
  final String colorHex;

  CategoryModel({
    required this.id,
    this.userId,
    required this.name,
    required this.type,
    required this.iconName,
    required this.colorHex,
  });

  bool get isSystemCategory => userId == null || userId!.isEmpty;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final rawUserId = json['userId'];
    return CategoryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: rawUserId is Map
          ? (rawUserId['_id'] ?? rawUserId['id'])?.toString()
          : rawUserId?.toString(),
      name: json['name'] ?? 'Uncategorized',
      type: json['type'] ?? 'expense',
      iconName: json['iconName'] ?? 'category',
      colorHex: json['colorHex'] ?? '#888888',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (userId != null) 'userId': userId,
      'name': name,
      'type': type,
      'iconName': iconName,
      'colorHex': colorHex,
    };
  }
}
