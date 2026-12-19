class Category {
  final int? id;
  final String name;
  final String type;
  final String createdAt;

  const Category({
    this.id,
    required this.name,
    required this.type,
    required this.createdAt,
  });

  Map<String, dynamic> toMap({bool includeId = false}) => {
    if (includeId && id != null) 'id': id,
    'name': name,
    'type': type,
    'created_at': createdAt,
  };

  factory Category.fromMap(Map<String, dynamic> map) => Category(
    id: map['id'] as int?,
    name: map['name'] as String? ?? '',
    type: map['type'] as String? ?? 'expense',
    createdAt: map['created_at'] as String? ?? '',
  );
}
