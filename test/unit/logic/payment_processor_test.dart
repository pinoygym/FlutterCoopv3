import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/logic/payment_processor.dart';

void main() {
  group('PaymentProcessor Tests', () {
    test('validatePayment returns error for invalid amounts', () {
      expect(PaymentProcessor.validatePayment(0, 1000), 'Amount must be greater than 0');
      expect(PaymentProcessor.validatePayment(-50, 1000), 'Amount must be greater than 0');
      expect(PaymentProcessor.validatePayment(1500, 1000), 'Amount exceeds remaining balance');
    });

    test('validatePayment returns null for valid amounts', () {
      expect(PaymentProcessor.validatePayment(500, 1000), null);
      expect(PaymentProcessor.validatePayment(1000, 1000), null);
    });

    test('calculateRemainingBalance returns correct value', () {
      expect(PaymentProcessor.calculateRemainingBalance(1000, 200), 800);
      expect(PaymentProcessor.calculateRemainingBalance(1000, 1000), 0);
    });

    test('determineNewStatus returns PAID when balance is 0', () {
      expect(PaymentProcessor.determineNewStatus(0), 'PAID');
      expect(PaymentProcessor.determineNewStatus(-10), 'PAID'); // Should handle negative slightly graceful
    });

    test('determineNewStatus returns ACTIVE when balance remains', () {
      expect(PaymentProcessor.determineNewStatus(100), 'ACTIVE');
    });
  });
}
