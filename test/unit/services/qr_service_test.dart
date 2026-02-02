import 'package:flutter_test/flutter_test.dart';
import 'package:bpaco_coop_one/features/member_dashboard/services/qr_service.dart';

void main() {
  group('QRService parseQRData Tests', () {
    test('Should parse simple numeric ID', () {
      final result = QRService.parseQRData('12345');
      expect(result['id'], '12345');
      expect(result['type'], 'member_id');
    });

    test('Should parse MEM- prefix format correctly', () {
      final result = QRService.parseQRData('MEM-001');
      expect(result['id'], '1');
      expect(result['type'], 'member_id_formatted');
    });

    test('Should parse MEM- prefix with integer correctly (MEM-1)', () {
      final result = QRService.parseQRData('MEM-1');
      expect(result['id'], '1');
      expect(result['type'], 'member_id_formatted');
    });

    test('Should parse JSON with MEM- prefix in ID', () {
      final jsonStr =
          '{"id": "MEM-001", "name": "John Doe", "type": "member_id"}';
      final result = QRService.parseQRData(jsonStr);
      expect(result['id'], '1');
      expect(result['name'], 'John Doe');
    });

    test('Should parse JSON with simple numeric ID', () {
      final jsonStr = '{"id": "123", "name": "Jane", "type": "member_id"}';
      final result = QRService.parseQRData(jsonStr);
      expect(result['id'], '123');
      expect(result['name'], 'Jane');
    });

    test('Should parse URL with numeric ID at the end', () {
      final result = QRService.parseQRData('https://example.com/members/999');
      expect(result['id'], '999');
      expect(result['type'], 'member_id_url');
    });

    test(
      'Should fallback to digit extraction for mixed strings if clear digits exist',
      () {
        final result = QRService.parseQRData('Member #55555');
        expect(result['id'], '55555');
        expect(result['type'], 'member_id_extracted');
      },
    );

    test('Should return unknown type for non-numeric garbage', () {
      final result = QRService.parseQRData('SomeRandomText');
      expect(result['id'], 'SomeRandomText');
      // The code might return 'unknown' or just fail to find an ID, depending on implementation
      // Current implementation returns the input as ID and type 'unknown'
      expect(result['type'], 'unknown');
    });
  });
}
