// lib/src/features/shared_access/presentation/widgets/invitation_code_card.dart

import 'package:flutter/material.dart';

class InvitationCodeCard extends StatelessWidget {
  final String code;
  final Duration remainingTime;
  final VoidCallback? onRegenerate;

  const InvitationCodeCard({
    super.key,
    required this.code,
    required this.remainingTime,
    this.onRegenerate,
  });

  @override
  Widget build(BuildContext context) {
    final minutes = remainingTime.inMinutes;
    final seconds = remainingTime.inSeconds % 60;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Invitation Code",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            // ---------------------------
            // CODE
            // ---------------------------
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.blue.withOpacity(0.1),
              ),
              child: Text(
                code,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ---------------------------
            // EXPIRY
            // ---------------------------
            Text(
              "Expires in $minutes min $seconds sec",
              style: TextStyle(color: Colors.grey[600]),
            ),

            if (onRegenerate != null) ...[
              const SizedBox(height: 16),

              TextButton.icon(
                onPressed: onRegenerate,
                icon: const Icon(Icons.refresh),
                label: const Text("Regenerate Code"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
