import 'package:flutter/material.dart';

IconData mapTransactionIcon(String name) {
  switch (name) {
    case "food":
      return Icons.fastfood;
    case "pharmacy":
      return Icons.local_pharmacy;
    case "store":
      return Icons.storefront;
    case "income":
      return Icons.savings;
    default:
      return Icons.payment;
  }
}
