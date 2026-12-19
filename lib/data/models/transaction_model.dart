class TransactionModel {
  final int? id;
  final int categoryId;
  final double amount;
  final String date;
  final String? note;
  final String? categoryName;
  final String? categoryType;

  TransactionModel({
    this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
    this.categoryName,
    this.categoryType,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'category_id': categoryId,
    'amount': amount,
    'date': date,
    'note': note,
  };

  factory TransactionModel.fromMap(Map<String, dynamic> map) => TransactionModel(
    id: map['id'] as int?,
    categoryId: map['category_id'] as int,
    amount: (map['amount'] as num).toDouble(),
    date: map['date'] as String,
    note: map['note'] as String?,
    categoryName: map['category_name'] as String?,
    categoryType: map['category_type'] as String?,
  );
}
