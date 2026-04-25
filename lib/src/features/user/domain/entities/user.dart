class User {
  final String userId;
  final String name;
  final String email;
  final String phone;
  final int age;

  // 🔑 ROLE
  final bool isTrustedUser; // true = TRUSTED_USER, false = PRIMARY USER

  // 💳 Finance
  final String financeAccountId;

  // 🛡️ Safety / protection (elderly-related, but NOT a role)
  final int? riskLevel;
  final double? spendingLimit;
  final List<String>? healthFlags;

  User({
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.age,
    required this.financeAccountId,
    this.isTrustedUser = false,
    this.riskLevel,
    this.spendingLimit,
    this.healthFlags,
  });

  // -------- Role helpers --------
  bool get isTrusted => isTrustedUser;
  bool get isPrimaryUser => !isTrustedUser;

  User copyWith({
    String? name,
    String? email,
    String? phone,
    int? age,
    String? financeAccountId,
    bool? isTrustedUser,
    int? riskLevel,
    double? spendingLimit,
    List<String>? healthFlags,
  }) {
    return User(
      userId: userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      financeAccountId: financeAccountId ?? this.financeAccountId,
      isTrustedUser: isTrustedUser ?? this.isTrustedUser,
      riskLevel: riskLevel ?? this.riskLevel,
      spendingLimit: spendingLimit ?? this.spendingLimit,
      healthFlags: healthFlags ?? this.healthFlags,
    );
  }
}
