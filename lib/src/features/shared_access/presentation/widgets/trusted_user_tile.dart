import 'package:flutter/material.dart';

class TrustedUserTile extends StatelessWidget {
  final String name;
  final String phone;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  const TrustedUserTile({
    super.key,
    required this.name,
    required this.phone,
    this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(phone),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: onRemove,
        ),
      ),
    );
  }
}
