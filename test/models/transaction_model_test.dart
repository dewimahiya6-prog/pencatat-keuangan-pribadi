import 'package:flutter_test/flutter_test.dart';
import 'package:pencatat_keuangan_pribadi/data/models/transaction_model.dart';

void main() {
  group('TransactionModel', () {
    test('toMap menghasilkan map yang benar', () {
      final tx = TransactionModel(
        id: 1,
        categoryId: 5,
        amount: 25000.50,
        date: '2025-01-15',
        note: 'Makan siang',
      );

      final map = tx.toMap();

      expect(map['id'], 1);
      expect(map['category_id'], 5);
      expect(map['amount'], 25000.50);
      expect(map['date'], '2025-01-15');
      expect(map['note'], 'Makan siang');
    });

    test('fromMap membuat TransactionModel dengan note', () {
      final map = {
        'id': 10,
        'category_id': 7,
        'amount': 100000.0,
        'date': '2025-02-20',
        'note': 'Bonus',
      };

      final tx = TransactionModel.fromMap(map);

      expect(tx.id, 10);
      expect(tx.categoryId, 7);
      expect(tx.amount, 100000.0);
      expect(tx.date, '2025-02-20');
      expect(tx.note, 'Bonus');
    });

    test('fromMap dengan note null tetap berjalan', () {
      final map = {
        'id': 11,
        'category_id': 7,
        'amount': 50000.0,
        'date': '2025-02-21',
        'note': null,
      };

      final tx = TransactionModel.fromMap(map);

      expect(tx.note, isNull);
      expect(tx.amount, 50000.0);
    });

    test('toMap lalu fromMap mempertahankan data (roundtrip)', () {
      final original = TransactionModel(
        id: 20,
        categoryId: 3,
        amount: 75000.25,
        date: '2025-04-01',
        note: 'Belanja',
      );

      final restored = TransactionModel.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.categoryId, original.categoryId);
      expect(restored.amount, original.amount);
      expect(restored.date, original.date);
      expect(restored.note, original.note);
    });
  });
}