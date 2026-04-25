// Path: lib/src/features/financial optimization/presentation/controller/weekly_report_controller.dart

import 'package:flutter/foundation.dart';
import '../../domain/entities/weekly_report_entity.dart';
import '../../application/usecases/generate_weekly_report.dart';
import '../../application/usecases/get_dashboard_data.dart'; // Import this

class WeeklyReportController extends ChangeNotifier {
  final GenerateWeeklyReportUseCase _generateWeeklyReportUseCase;
  final GetDashboardDataUseCase _getDashboardDataUseCase; // New dependency

  WeeklyReportEntity? weeklyReport;
  bool isLoading = false;
  String? errorMessage;

  WeeklyReportController({
    required GenerateWeeklyReportUseCase generateWeeklyReportUseCase,
    required GetDashboardDataUseCase getDashboardDataUseCase, // Inject this
  })  : _generateWeeklyReportUseCase = generateWeeklyReportUseCase,
        _getDashboardDataUseCase = getDashboardDataUseCase;

  Future<void> loadReport() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Step 1: Fetch the Budget Data first to get the "Total Monthly Limit"
      final budgetEntity = await _getDashboardDataUseCase.execute();
      final double totalLimit = budgetEntity.totalMonthlyLimit;

      // Step 2: Generate the Report, passing the limit for the "15% Spike" calculation
      // This fixes the "not_enough_positional_arguments" error
      weeklyReport = await _generateWeeklyReportUseCase.execute(totalLimit);
      
    } catch (e) {
      errorMessage = "Failed to load report: $e";
      debugPrint(errorMessage); // Use debugPrint instead of print
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}