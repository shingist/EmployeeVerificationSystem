import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminNotificationScreen extends StatefulWidget {
  const AdminNotificationScreen({super.key});

  @override
  State<AdminNotificationScreen> createState() =>
      _AdminNotificationScreenState();
}

class _AdminNotificationScreenState extends State<AdminNotificationScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String adminUid = FirebaseAuth.instance.currentUser?.uid ?? '';
  final TextEditingController messageController = TextEditingController();
  String selectedRole = 'Employee';

  Future<void> sendNotification() async {
    final message = messageController.text.trim();
    if (message.isEmpty) return;

    final senderEmail = FirebaseAuth.instance.currentUser?.email ?? 'Admin';

    try {
      final snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: selectedRole)
          .get();

      if (snapshot.docs.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('No $selectedRole users found')));
        return;
      }

      for (final doc in snapshot.docs) {
        final uid = doc['uid'] ?? doc.id;
        await _firestore
            .collection('notifications')
            .doc(uid)
            .collection('notifications')
            .add({
              'message': message,
              'sender': senderEmail,
              'senderUid': adminUid,
              'timestamp': Timestamp.now(),
              'read': false,
            });
      }

      messageController.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Notification sent')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  Future<void> markAsRead(String docId) async {
    await _firestore
        .collection('notifications')
        .doc(adminUid)
        .collection('notifications')
        .doc(docId)
        .update({'read': true});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('notifications')
              .doc(adminUid)
              .collection('notifications')
              .where('read', isEqualTo: false)
              .snapshots(),
          builder: (context, snapshot) {
            final unreadCount = snapshot.hasData
                ? snapshot.data!.docs.length
                : 0;
            return Text('Notifications ($unreadCount)');
          },
        ),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('notifications')
                  .doc(adminUid)
                  .collection('notifications')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      'No notifications.',
                      style: TextStyle(color: textColor),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final doc = messages[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final message = data['message'] ?? '';
                    final sender = data['sender'] ?? 'Unknown';
                    final timestamp = (data['timestamp'] as Timestamp?)
                        ?.toDate();
                    final isRead = data['read'] ?? false;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      color: isRead
                          ? theme.cardColor
                          : theme.colorScheme.primary.withOpacity(0.1),
                      child: ListTile(
                        title: Text(
                          message,
                          style: TextStyle(color: textColor),
                        ),
                        subtitle: Text(
                          'From: $sender\n${timestamp?.toLocal()}',
                          style: TextStyle(
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                        ),
                        isThreeLine: true,
                        onTap: () => markAsRead(doc.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: messageController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Type message to send',
                    filled: true,
                    fillColor: theme.cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  style: TextStyle(color: textColor),
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  value: selectedRole,
                  items: const [
                    DropdownMenuItem(
                      value: 'Employee',
                      child: Text('Employee'),
                    ),
                    DropdownMenuItem(value: 'HR', child: Text('HR')),
                  ],
                  onChanged: (value) => setState(() => selectedRole = value!),
                  dropdownColor: theme.cardColor,
                  iconEnabledColor: theme.colorScheme.primary,
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: sendNotification,
                  icon: const Icon(Icons.send),
                  label: const Text('Send Notification'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 14,
                    ),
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
        ],
      ),
    );
  }
}
