class SubscriptionEntity {
  final String id;
  final String name;
  final double amount;
  final DateTime renewalDate; // The error mentioned this is required
  final String icon;

  SubscriptionEntity({
    required this.id,
    required this.name,
    required this.amount,
    required this.renewalDate,
    this.icon = 'subscription', // Default value
  });
}