import '../entities/user.dart';

abstract class UserFactory {
  User createUser(Map<String, dynamic> json);
}

class ConcreteUserFactory implements UserFactory {
  @override
  User createUser(Map<String, dynamic> json) {
    return User(
      userId: json['userId'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      age: json['age'] ?? 0,

      // 💳 Finance
      financeAccountId: json['financeAccountId'] ?? '',

      // 🔑 Role
      isTrustedUser: json['isTrustedUser'] ?? false,

      // 🛡️ Optional safety / elderly-related data
      riskLevel: json['riskLevel'],
      spendingLimit: json['spendingLimit'] != null
          ? (json['spendingLimit'] as num).toDouble()
          : null,
      healthFlags: json['healthFlags'] != null
          ? List<String>.from(json['healthFlags'])
          : null,
    );
  }
}
