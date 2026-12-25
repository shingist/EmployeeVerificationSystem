import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/employee_dashboard_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/employee_notification_details.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EmployeeNotificationsScreen extends StatelessWidget {
  const EmployeeNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(body: Center(child: Text('User not logged in.')));
    }

    final notificationStream = FirebaseFirestore.instance
        .collection('notifications')
        .where('recipientUid', isEqualTo: uid)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const EmployeeDashboardScreen(),
              ),
              (route) => false,
            );
          },
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: notificationStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                '⚠️ Error loading notifications. Please try again later.',
                style: TextStyle(fontSize: 16, color: theme.colorScheme.error),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text(
                '🎉 No notifications yet.',
                style: TextStyle(fontSize: 16, color: textColor),
              ),
            );
          }

          final notifications = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final aTime = (a.data() as Map<String, dynamic>)['timestamp'];
              final bTime = (b.data() as Map<String, dynamic>)['timestamp'];
              final aDate = aTime is Timestamp ? aTime.toDate() : DateTime.fromMillisecondsSinceEpoch(0);
              final bDate = bTime is Timestamp ? bTime.toDate() : DateTime.fromMillisecondsSinceEpoch(0);
              return bDate.compareTo(aDate);
            });

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            separatorBuilder: (_, __) => Divider(color: theme.dividerColor),
            itemBuilder: (context, index) {
              final doc = notifications[index];
              final data = doc.data() as Map<String, dynamic>;
              final message = data['message'] ?? 'No message';
              final sender = data['sender'] ?? data['from'] ?? 'System';
              final senderUid = data['senderUid'] ?? '';
              final timestamp = (data['timestamp'] as Timestamp?)?.toDate();
              final isRead = data['read'] == true;

              return Card(
                color: theme.cardColor,
                elevation: 2,
                child: ListTile(
                  leading: Icon(
                    Icons.notifications_active,
                    color: isRead
                        ? theme.colorScheme.secondary
                        : theme.colorScheme.primary,
                  ),
                  title: Text(
                    message,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isRead ? theme.colorScheme.secondary : textColor,
                    ),
                  ),
                  subtitle: Text(
                    'From: $sender • ${timestamp != null ? timestamp.toLocal() : 'Unknown time'}',
                    style: TextStyle(fontSize: 13, color: theme.hintColor),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NotificationDetailScreen(
                          uid: uid,
                          docId: doc.id,
                          message: message,
                          sender: sender,
                          senderUid: senderUid,
                          timestamp: timestamp,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
