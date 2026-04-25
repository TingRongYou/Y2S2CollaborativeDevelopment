import 'dart:math'; // Required for the 'pow' function
import '../../domain/entities/financial_entities.dart';

class CalculateLoanSimulation {
  
  // Use 'LoanSimulationResult' (not LoanResult)
  LoanSimulationResult execute(double amount, double rate, int years) {
    
    final double monthlyRate = rate / 100 / 12;
    final int totalMonths = years * 12;

    double monthlyPayment = 0.0;
    
    // Safety check to avoid division by zero if rate is 0%
    if (monthlyRate != 0) {
      monthlyPayment = (amount * monthlyRate) / 
          (1 - pow(1 + monthlyRate, -totalMonths));
    } else {
      monthlyPayment = amount / totalMonths;
    }

    final double totalPayment = monthlyPayment * totalMonths;
    final double totalInterest = totalPayment - amount;

    // Return the correct class name with all required fields
    return LoanSimulationResult(
      monthlyPayment: monthlyPayment,
      totalInterest: totalInterest,
      totalPayment: totalPayment, // This was missing in your snippet
      payoffDate: DateTime.now().add(Duration(days: totalMonths * 30)),
    );
  }
}