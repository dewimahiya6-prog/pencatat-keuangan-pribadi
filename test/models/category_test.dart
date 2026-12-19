import 'package:flutter_test/flutter_test.dart';
import 'package:pencatat_keuangan_pribadi/data/models/category.dart';

void main() {
  group('Category', () {
    test('toMap menghasilkan map dengan key dan value yang benar', () {
      final category = Category(
        id: 1,
        name: 'Makanan',
        type: 'expense',
        createdAt: '2025-01-15 10:30:00',
      );

      final map = category.toMap();

      expect(map, {
        'id': 1,
        'name': 'Makanan',
        'type': 'expense',
        'created_at': '2025-01-15 10:30:00',
      });
    });

    test('fromMap membuat Category dengan nilai yang benar', () {
      final map = {
        'id': 2,
        'name': 'Gaji',
        'type': 'income',
        'created_at': '2025-02-01 08:00:00',
      };

      final category = Category.fromMap(map);

      expect(category.id, 2);
      expect(category.name, 'Gaji');
      expect(category.type, 'income');
      expect(category.createdAt, '2025-02-01 08:00:00');
    });

    test('toMap lalu fromMap mempertahankan data (roundtrip)', () {
      final original = Category(
        id: 3,
        name: 'Transportasi',
        type: 'expense',
        createdAt: '2025-03-10 12:00:00',
      );

      final restored = Category.fromMap(original.toMap());

      expect(restored.id, original.id);
      expect(restored.name, original.name);
      expect(restored.type, original.type);
      expect(restored.createdAt, original.createdAt);
    });
  });
}