import 'package:flutter/material.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool alert = true;
  bool reminder = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notification Settings")),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Emergency Alerts"),
            value: alert,
            onChanged: (v) => setState(() => alert = v),
          ),
          SwitchListTile(
            title: const Text("Daily Reminders"),
            value: reminder,
            onChanged: (v) => setState(() => reminder = v),
          ),
        ],
      ),
    );
  }
}
