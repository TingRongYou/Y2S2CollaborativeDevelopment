class CurrencyRate {
  final String code; // e.g., "USD"
  final String name; // e.g., "United States Dollar"
  final double rateToMYR; // e.g., 4.65
  final String flagUrl; // Can be an Emoji (🇺🇸) OR an Image URL (https://...)

  CurrencyRate({
    required this.code,
    required this.name,
    required this.rateToMYR,
    this.flagUrl = '',
  });

  factory CurrencyRate.fromMap(Map<String, dynamic> data) {
    return CurrencyRate(
      code: data['code'] ?? '',
      name: data['name'] ?? '',
      // ✅ CLEANER: Direct cast since you fixed the database!
      rateToMYR: (data['rateToMYR'] ?? 1.0).toDouble(),
      flagUrl: data['flagUrl'] ?? '',
    );
  }
}
