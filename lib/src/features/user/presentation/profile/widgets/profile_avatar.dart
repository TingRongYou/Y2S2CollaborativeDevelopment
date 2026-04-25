import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final double size;

  const ProfileAvatar({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: Colors.deepPurple.shade100,
      child: Icon(Icons.person, size: size * 0.6, color: Colors.deepPurple),
    );
  }
}
