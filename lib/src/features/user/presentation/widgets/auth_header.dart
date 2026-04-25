import 'package:flutter/material.dart';

class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const AuthHeader({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center, // ✅ CENTER
      children: [
        const SizedBox(height: 16),

        // ICON / ILLUSTRATION
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Colors.deepPurple.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.lock_outline,
            size: 56,
            color: Colors.deepPurple,
          ),
        ),

        const SizedBox(height: 24),

        // TITLE
        Text(
          title,
          textAlign: TextAlign.center, // ✅ CENTER
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        // SUBTITLE
        Text(
          subtitle,
          textAlign: TextAlign.center, // ✅ CENTER
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}
