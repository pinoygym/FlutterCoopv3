import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/logic/member_validator.dart';

void main() {
  group('MemberValidator Tests', () {
    test('validateName returns error for empty', () {
      expect(MemberValidator.validateName(null), 'Name is required');
      expect(MemberValidator.validateName(''), 'Name is required');
      expect(MemberValidator.validateName(' '), 'Name is required');
    });

    test('validateName returns error for short name', () {
      expect(MemberValidator.validateName('A'), 'Name must be at least 2 characters');
    });

    test('validateName returns null for valid name', () {
      expect(MemberValidator.validateName('John'), null);
    });

    test('validateEmail returns error for invalid format', () {
      expect(MemberValidator.validateEmail('invalid'), 'Invalid email format');
      expect(MemberValidator.validateEmail('test@'), 'Invalid email format');
    });

    test('validateEmail returns null for valid email', () {
      expect(MemberValidator.validateEmail('test@example.com'), null);
      expect(MemberValidator.validateEmail('user.name@domain.co.uk'), null);
    });

    test('validateEmail allows null/empty', () {
      expect(MemberValidator.validateEmail(null), null);
      expect(MemberValidator.validateEmail(''), null);
    });

    test('validatePhone returns error for invalid format', () {
      expect(MemberValidator.validatePhone('abc'), 'Invalid phone format');
    });

    test('validatePhone returns null for valid phone', () {
      expect(MemberValidator.validatePhone('09123456789'), null);
      expect(MemberValidator.validatePhone('+639123456789'), null);
    });
  });
}
