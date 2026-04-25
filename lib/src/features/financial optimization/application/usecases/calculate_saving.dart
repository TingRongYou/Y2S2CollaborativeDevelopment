class CalculateSavingsUseCase {
  // Logic: (Target - Current) / Months Remaining
  double execute(double target, double current, DateTime deadline) {
    if (current >= target) return 0.0;

    DateTime now = DateTime.now();
    int months = (deadline.year - now.year) * 12 + deadline.month - now.month;
    
    if (months <= 0) months = 1; // Prevent division by zero

    double remaining = target - current;
    return remaining / months;
  }
}