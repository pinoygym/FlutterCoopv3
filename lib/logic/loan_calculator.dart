class LoanCalculator {
  /// Calculate the total amount with interest
  static double calculateTotalAmount(double principal, double interestRate) {
    return principal + (principal * (interestRate / 100));
  }

  /// Calculate the due date based on term in days
  static DateTime calculateDueDate(DateTime startDate, int durationDays) {
    return startDate.add(Duration(days: durationDays));
  }

  /// Calculate interest amount only
  static double calculateInterest(double principal, double interestRate) {
    return principal * (interestRate / 100);
  }

  /// Calculate monthly amortization (simple estimation)
  static double calculateMonthlyAmortization(double totalAmount, int durationDays) {
    // Assuming 30 days per month
    final months = durationDays / 30;
    if (months <= 0) return totalAmount;
    return totalAmount / months;
  }
}
