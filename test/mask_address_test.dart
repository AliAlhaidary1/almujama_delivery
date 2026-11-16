import 'package:flutter_test/flutter_test.dart';
import 'package:sareemart_delivery/widgets/common.dart';

void main() {
  group('maskAddress', () {
    test('masks the embedded phone inside a snapshot-formatted address', () {
      const raw =
          'Lab Address Street 1  LabCity LabCity Lab Yemen- Lab Customer B 770000002/';
      final masked = maskAddress(raw);
      expect(masked.contains('770000002'), isFalse);
      expect(masked.contains('77****002'), isTrue);
    });

    test('masks a 9-digit run and preserves surrounding text', () {
      final masked = maskAddress('P13 Home 770000099, near market');
      expect(masked.contains('770000099'), isFalse);
      expect(masked, contains('P13 Home'));
      expect(masked, contains('near market'));
    });

    test('leaves 5-digit pincodes and short numbers untouched', () {
      expect(maskAddress('Sanaa Yemen-12345'), 'Sanaa Yemen-12345');
    });

    test('handles empty and null-ish input', () {
      expect(maskAddress(''), '');
      expect(maskAddress(null), '');
    });
  });
}
