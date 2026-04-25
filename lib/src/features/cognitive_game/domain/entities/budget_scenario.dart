class BudgetScenario {
  final String id;
  final String description; // The Question
  final List<String> options; // The Choices (e.g., ["Save it", "Spend it"])
  final int correctOptionIndex; // The Answer (0, 1, 2...)
  final String feedback; // (Optional) Explanation for the user

  BudgetScenario({
    required this.id,
    required this.description,
    required this.options,
    required this.correctOptionIndex,
    this.feedback = '',
  });

  factory BudgetScenario.fromMap(Map<String, dynamic> data) {
    return BudgetScenario(
      id: data['id'] ?? '',
      description: data['description'] ?? 'Unknown Scenario',
      // ✅ Handle List from Firebase safely
      options: List<String>.from(data['options'] ?? []),
      correctOptionIndex: data['correctOptionIndex'] ?? 0,
      feedback: data['feedback'] ?? '',
    );
  }
}
