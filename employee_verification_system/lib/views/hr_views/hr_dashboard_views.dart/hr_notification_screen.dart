import 'package:employee_verification_system/models/hr_models/notification_model.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/hr_notification_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'hr_notification_details.dart';

class HRNotificationScreen extends StatelessWidget {
  const HRNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<HRNotificationViewModel>(context);
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final uid = vm.currentUid;

    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Error: HR not logged in')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('HR Notifications'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Row(
        children: [
          Expanded(
            flex: 2,
            child: StreamBuilder<List<NotificationModel>>(
              stream: vm.getNotificationsStream(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final notifications = snapshot.data!;
                if (notifications.isEmpty) {
                  return Center(
                    child: Text(
                      'No notifications found.',
                      style: TextStyle(color: textColor),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notif = notifications[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      color: theme.cardColor,
                      elevation: 2,
                      child: ListTile(
                        title: Text(
                          notif.message,
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'From: ${notif.senderEmail}',
                              style: TextStyle(
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            Text(
                              'Received: ${notif.timestamp.toLocal()}',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.textTheme.bodySmall?.color,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HRNotificationDetailScreen(
                                uid: uid,
                                docId: '',
                                message: notif.message,
                                senderEmail: notif.senderEmail,
                                senderUid: notif.senderUid,
                                timestamp: notif.timestamp,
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
          ),

          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.all(16),
              color: theme.colorScheme.surfaceVariant,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Send Notification',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: vm.emailController,
                    decoration: InputDecoration(
                      labelText: 'Recipient Email',
                      prefixIcon: const Icon(Icons.email),
                      filled: true,
                      fillColor: theme.cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    style: TextStyle(color: textColor),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: vm.messageController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Message',
                      prefixIcon: const Icon(Icons.message),
                      filled: true,
                      fillColor: theme.cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    style: TextStyle(color: textColor),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: vm.isSending
                        ? null
                        : () async {
                            final result = await vm.sendNotification();
                            if (result != null) {
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text(result)));
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('📩 Notification sent'),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.send),
                    label: const Text('Send'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
