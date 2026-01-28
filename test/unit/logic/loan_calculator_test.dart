import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/logic/loan_calculator.dart';

void main() {
  group('LoanCalculator Tests', () {
    test('calculateInterest returns correct amount', () {
      expect(LoanCalculator.calculateInterest(1000, 10), 100);
      expect(LoanCalculator.calculateInterest(5000, 12), 600);
      expect(LoanCalculator.calculateInterest(0, 10), 0);
    });

    test('calculateTotalAmount returns principal plus interest', () {
      expect(LoanCalculator.calculateTotalAmount(1000, 10), 1100);
      expect(LoanCalculator.calculateTotalAmount(5000, 12), 5600);
    });

    test('calculateDueDate returns correct date', () {
      final start = DateTime(2025, 1, 1);
      final due = LoanCalculator.calculateDueDate(start, 30);
      expect(due, DateTime(2025, 1, 31));
    });

    test('calculateMonthlyAmortization returns correct monthly payment', () {
      // 6000 for 60 days (approx 2 months) -> 3000 per month
      expect(LoanCalculator.calculateMonthlyAmortization(6000, 60), 3000);
      
      // 3000 for 30 days (1 month) -> 3000
      expect(LoanCalculator.calculateMonthlyAmortization(3000, 30), 3000);
    });
  });
}
