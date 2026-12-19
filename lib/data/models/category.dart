
class Category {
  final int? id;
  final String name;
  final String type;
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
      'created_at': createdAt,
    };
  }

  factory Category.fromMap(
    Map<String, dynamic> map,
  ) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: map['type'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
