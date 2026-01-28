class PaymentProcessor {
  /// Validate if payment amount is valid
  static String? validatePayment(double amount, double remainingBalance) {
    if (amount <= 0) return 'Amount must be greater than 0';
    if (amount > remainingBalance) return 'Amount exceeds remaining balance';
    return null;
  }

  /// Calculate new remaining balance
  static double calculateRemainingBalance(double currentBalance, double paymentAmount) {
    return currentBalance - paymentAmount;
  }

  /// Determine loan status after payment
  static String determineNewStatus(double remainingBalance) {
    if (remainingBalance <= 0) {
      return 'PAID';
    }
    return 'ACTIVE';
  }
}
