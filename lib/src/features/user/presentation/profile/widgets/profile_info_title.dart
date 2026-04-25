import 'package:flutter/material.dart';

class ProfileInfoTitle extends StatelessWidget {
  final String title;

  const ProfileInfoTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        title,
        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
      ),
    );
  }
}
