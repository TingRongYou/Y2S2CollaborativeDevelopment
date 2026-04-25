import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

// Import UserBloc
import '../../../user/presentation/state/user_bloc.dart';
import '../../../user/presentation/state/user_state.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Get User ID safely
    final userState = context.read<UserBloc>().state;
    String userId = '';
    if (userState is UserLoaded) {
      userId = userState.user.userId;
    } else {
      return const Scaffold(body: Center(child: Text("User not found")));
    }

    return Scaffold(
      backgroundColor: Colors.grey[50], // Softer background
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: const Color(0xFF4A3780),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // REAL FEATURE: Mark all as read
          TextButton(
            onPressed: () => _markAllAsRead(userId),
            child: const Text(
              "Mark all read",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('userId', isEqualTo: userId)
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final docs = snapshot.data!.docs;

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 10),
            itemCount: docs.length,
            separatorBuilder: (ctx, i) => const Divider(height: 1, indent: 70),
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final String id = docs[index].id;
              
              return _buildNotificationItem(id, data);
            },
          );
        },
      ),
    );
  }

  // --- WIDGET: Notification Item ---
  Widget _buildNotificationItem(String id, Map<String, dynamic> data) {
    final String title = data['title'] ?? 'Alert';
    final String body = data['body'] ?? '';
    final bool isRead = data['isRead'] ?? false;
    final String type = data['type'] ?? 'info'; // warning, alert, info
    final DateTime? time = (data['timestamp'] as Timestamp?)?.toDate();

    // Determine Color & Icon based on Type
    Color iconColor;
    IconData iconData;

    switch (type) {
      case 'warning':
        iconColor = Colors.orange;
        iconData = Icons.warning_amber_rounded;
        break;
      case 'alert':
        iconColor = Colors.red;
        iconData = Icons.error_outline;
        break;
      case 'info':
      default:
        iconColor = Colors.deepPurple;
        iconData = Icons.notifications_none_outlined;
        break;
    }

    return Dismissible(
      key: Key(id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        FirebaseFirestore.instance.collection('notifications').doc(id).delete();
      },
      child: Container(
        color: isRead ? Colors.transparent : iconColor.withOpacity(0.05),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: isRead ? Colors.grey[200] : iconColor.withOpacity(0.1),
            child: Icon(
              iconData,
              color: isRead ? Colors.grey : iconColor,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
              color: isRead ? Colors.black87 : Colors.black,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                body,
                style: TextStyle(color: Colors.grey[700]),
                maxLines: 3, 
                overflow: TextOverflow.ellipsis,
              ),
              if (time != null) ...[
                const SizedBox(height: 6),
                Text(
                  DateFormat('MMM d, h:mm a').format(time),
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ]
            ],
          ),
          onTap: () {
            if (!isRead) {
              FirebaseFirestore.instance
                  .collection('notifications')
                  .doc(id)
                  .update({'isRead': true});
            }
          },
        ),
      ),
    );
  }

  // --- WIDGET: Empty State ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: Colors.deepPurple[100]),
          const SizedBox(height: 20),
          Text(
            "All caught up!",
            style: TextStyle(
              color: Colors.deepPurple[900], 
              fontSize: 18, 
              fontWeight: FontWeight.bold
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "No new notifications at the moment.",
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // --- ACTION: Mark All as Read ---
  Future<void> _markAllAsRead(String userId) async {
    final batch = FirebaseFirestore.instance.batch();
    final snapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .get();

    for (var doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }

    await batch.commit();
  }
}