import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/alert.dart';

class AlertsPage extends StatefulWidget {
  final String trustedUserId;

  const AlertsPage({super.key, required this.trustedUserId});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final Set<String> _selectedIds = {};
  bool get _selectionMode => _selectedIds.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _selectionMode
              ? "${_selectedIds.length} selected"
              : "Security Alerts",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          if (_selectionMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSelected,
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection("alerts")
            .where("trustedUserIds", arrayContains: widget.trustedUserId)
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _emptyState();
          }

          final alerts = snapshot.data!.docs
              .map((doc) => Alert.fromFirestore(doc.id, doc.data()))
              .toList();

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: alerts.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 70),
            itemBuilder: (_, index) => _alertItem(context, alerts[index]),
          );
        },
      ),
    );
  }

  // =======================================================
  // ALERT LIST ITEM
  // =======================================================
  Widget _alertItem(BuildContext context, Alert alert) {
    final color = _colorFor(alert.type);
    final localTime = alert.createdAt.toLocal();
    final selected = _selectedIds.contains(alert.id);

    return InkWell(
      onLongPress: () {
        setState(() => _selectedIds.add(alert.id));
      },
      onTap: () {
        if (_selectionMode) {
          setState(() {
            selected
                ? _selectedIds.remove(alert.id)
                : _selectedIds.add(alert.id);
          });
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => _AlertDetailView(alert: alert)),
          );
        }
      },
      child: Container(
        color: selected
            ? Colors.deepPurple.withOpacity(0.12)
            : alert.isRead
            ? Colors.transparent
            : color.withOpacity(0.05),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: alert.isRead
                ? Colors.grey[200]
                : color.withOpacity(0.1),
            child: Icon(
              _iconFor(alert.type),
              color: alert.isRead ? Colors.grey : color,
            ),
          ),
          title: Text(
            alert.title,
            style: TextStyle(
              fontWeight: alert.isRead ? FontWeight.normal : FontWeight.bold,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(alert.message),
              const SizedBox(height: 4),
              Text(
                DateFormat('MMM d, h:mm a').format(localTime),
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
          trailing: selected
              ? const Icon(Icons.check_circle, color: Colors.deepPurple)
              : !alert.isRead
              ? const Icon(Icons.circle, color: Colors.blue, size: 10)
              : null,
        ),
      ),
    );
  }

  // =======================================================
  // DELETE
  // =======================================================
  Future<void> _deleteSelected() async {
    final batch = FirebaseFirestore.instance.batch();

    for (final id in _selectedIds) {
      batch.delete(FirebaseFirestore.instance.collection("alerts").doc(id));
    }

    await batch.commit();
    setState(() => _selectedIds.clear());
  }

  Widget _emptyState() {
    return const Center(
      child: Text(
        "No active alerts found",
        style: TextStyle(color: Colors.grey),
      ),
    );
  }

  IconData _iconFor(AlertType type) {
    switch (type) {
      case AlertType.sos:
        return Icons.warning_amber_rounded;
      case AlertType.spendingLimit:
        return Icons.trending_up;
      case AlertType.suspicious:
        return Icons.report_problem;
      case AlertType.alert:
        return Icons.error_outline_rounded;
      case AlertType.warning:
        return Icons.warning_amber_rounded;
      case AlertType.info:
        return Icons.info_outline_rounded;
    }
  }

  Color _colorFor(AlertType type) {
    switch (type) {
      case AlertType.sos:
        return Colors.red;
      case AlertType.spendingLimit:
        return Colors.orange;
      case AlertType.suspicious:
        return Colors.deepOrange;
      case AlertType.alert: // ADDED
        return Colors.pink;
      case AlertType.info:
        return Colors.blue;
      case AlertType.warning: // ADDED
        return Colors.pinkAccent;
    }
  }
}

// =======================================================
// ALERT DETAIL VIEW (WHITE APPBAR + MANUAL READ)
// =======================================================
class _AlertDetailView extends StatefulWidget {
  final Alert alert;

  const _AlertDetailView({required this.alert});

  @override
  State<_AlertDetailView> createState() => _AlertDetailViewState();
}

class _AlertDetailViewState extends State<_AlertDetailView> {
  late bool _isRead;

  @override
  void initState() {
    super.initState();
    _isRead = widget.alert.isRead;
  }

  Future<void> _markAsRead() async {
    await FirebaseFirestore.instance
        .collection("alerts")
        .doc(widget.alert.id)
        .update({"isRead": true});

    setState(() => _isRead = true);
  }

  @override
  Widget build(BuildContext context) {
    // Force white status bar
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    final localTime = widget.alert.createdAt.toLocal();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Alert Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row("Type", widget.alert.title),
                    _row(
                      "Time",
                      DateFormat('dd/MM/yyyy HH:mm').format(localTime),
                    ),
                    _row("Status", _isRead ? "READ" : "UNREAD"),
                    _row("Message", widget.alert.message),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (!_isRead)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _markAsRead,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    "Mark as Read",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white, // ✅ FIXED
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
