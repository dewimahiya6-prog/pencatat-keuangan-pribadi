class Category {
  final int? id;
  final String name;
  final String type; // 'income' atau 'expense'
  final String createdAt;

  Category({
    this.id,
    required this.name,
    required this.type,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'createdAt': createdAt,
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      createdAt: map['createdAt'] ?? '',
    );
  }
}