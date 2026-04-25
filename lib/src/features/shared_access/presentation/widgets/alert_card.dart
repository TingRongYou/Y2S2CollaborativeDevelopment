import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/alert.dart';

class AlertCard extends StatelessWidget {
  final AlertType type;
  final String title;
  final String subtitle;
  final DateTime createdAt;

  /// Optional (SOS has no amount)
  final double? amount;

  final bool isRead;
  final VoidCallback? onCall;
  final VoidCallback? onMarkRead;

  const AlertCard({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.createdAt,
    this.amount,
    this.isRead = false,
    this.onCall,
    this.onMarkRead,
  });

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd MMM yyyy, hh:mm a').format(createdAt);

    final _AlertStyle style = _styleForType(type);

    return Card(
      elevation: isRead ? 0 : 3,
      color: isRead ? Colors.grey.shade100 : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // =========================
            // MAIN CONTENT
            // =========================
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ICON
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: style.color.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(style.icon, color: style.color),
                ),

                const SizedBox(width: 16),

                // TEXT
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isRead
                              ? FontWeight.w500
                              : FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(subtitle, style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 10),
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                // AMOUNT (optional)
                if (amount != null)
                  Text(
                    "RM ${amount!.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: style.color,
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // =========================
            // ACTION BUTTONS
            // =========================
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onCall != null)
                  TextButton.icon(
                    onPressed: onCall,
                    icon: const Icon(Icons.call),
                    label: const Text("Call"),
                  ),

                if (!isRead)
                  TextButton.icon(
                    onPressed: onMarkRead,
                    icon: const Icon(Icons.check),
                    label: const Text("Mark as Read"),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =======================================================
  // STYLE PER ALERT TYPE (FIXED ENUMS)
  // =======================================================
  _AlertStyle _styleForType(AlertType type) {
    switch (type) {
      case AlertType.sos:
        return const _AlertStyle(icon: Icons.sos_rounded, color: Colors.red);

      case AlertType.suspicious:
        return const _AlertStyle(
          icon: Icons.warning_amber_rounded,
          color: Colors.orange,
        );

      case AlertType.spendingLimit:
        return const _AlertStyle(
          icon: Icons.trending_up,
          color: Colors.deepPurple,
        );

      case AlertType.alert: // e.g., "Unusual Transaction"
        return const _AlertStyle(
          icon: Icons.error_outline_rounded, 
          color: Colors.redAccent,
        );

      case AlertType.warning: // e.g., "Budget Exceeded"
        return const _AlertStyle(
          icon: Icons.warning_amber_rounded, 
          color: Colors.orange,
        );

      case AlertType.info: // e.g., "Low Balance"
        return const _AlertStyle(
          icon: Icons.info_outline_rounded, 
          color: Colors.blue,
        );
    }
  }
}

// =======================================================
// INTERNAL STYLE MODEL
// =======================================================
class _AlertStyle {
  final IconData icon;
  final Color color;

  const _AlertStyle({required this.icon, required this.color});
}
