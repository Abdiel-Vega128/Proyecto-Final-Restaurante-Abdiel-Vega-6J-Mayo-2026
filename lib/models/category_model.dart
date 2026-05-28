class CategoryModel {
  final String id;
  final String name;
  final String iconUrl;
  final DateTime createdAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.iconUrl = '',
    required this.createdAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map, String id) {
    return CategoryModel(
      id: id,
      name: map['name'] ?? '',
      iconUrl: map['iconUrl'] ?? '',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as dynamic).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'iconUrl': iconUrl,
      'createdAt': createdAt,
    };
  }
}