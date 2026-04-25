import 'package:flutter/material.dart';

class RemoveTrustedUserDialog extends StatelessWidget {
  final String userName;
  final VoidCallback onConfirm;

  const RemoveTrustedUserDialog({
    super.key,
    required this.userName,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Remove Access"),
      content: Text("Are you sure you want to remove access for $userName?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () {
            Navigator.pop(context);
            onConfirm();
          },
          child: const Text("Confirm"),
        ),
      ],
    );
  }
}
