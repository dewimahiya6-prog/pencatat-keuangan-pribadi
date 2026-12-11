class TransactionModel {
  final int? id;
  final int categoryId;
  final double amount;
  final String date;
  final String? note;

  TransactionModel({
    this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'amount': amount,
      'date': date,
      'note': note,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      categoryId: map['category_id'],
      amount: map['amount'],
      date: map['date'],
      note: map['note'],
    );
  }
}