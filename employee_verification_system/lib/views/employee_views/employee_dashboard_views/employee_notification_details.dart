import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationDetailScreen extends StatelessWidget {
  final String uid;
  final String docId;
  final String message;
  final String sender;
  final String senderUid;
  final DateTime? timestamp;

  const NotificationDetailScreen({
    super.key,
    required this.uid,
    required this.docId,
    required this.message,
    required this.sender,
    required this.senderUid,
    required this.timestamp,
  });

  Future<void> markAsRead() async {
    await FirebaseFirestore.instance
        .collection('notifications')
        .doc(docId)
        .update({'read': true});
  }

  Future<void> sendReply(BuildContext context, String replyMessage) async {
    try {
      if (senderUid.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sender UID missing. Cannot send reply.'),
          ),
        );
        return;
      }

      await FirebaseFirestore.instance.collection('notifications').add({
        'recipientUid': senderUid,
        'recipientRole': 'HR',
        'message': replyMessage,
        'timestamp': Timestamp.now(),
        'sender': uid,
        'from': sender,
        'senderUid': uid,
        'senderEmail': sender,
        'read': false,
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reply sent successfully')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending reply: ${e.toString()}')),
      );
    }
  }

  void showReplyDialog(BuildContext context) {
    final theme = Theme.of(context);
    final replyController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reply to Notification'),
        content: TextField(
          controller: replyController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Type your reply here...',
            filled: true,
            fillColor: theme.cardColor,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          style: TextStyle(color: theme.textTheme.bodyLarge?.color),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final reply = replyController.text.trim();
              if (reply.isNotEmpty) {
                sendReply(context, reply);
                Navigator.pop(context);
              }
            },
            child: const Text('Send'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    markAsRead();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Detail'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 3,
          color: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: TextStyle(fontSize: 16, color: textColor)),
                const SizedBox(height: 12),
                Text(
                  'From: $sender',
                  style: TextStyle(color: theme.colorScheme.secondary),
                ),
                if (timestamp != null)
                  Text(
                    'Received: ${timestamp!.toLocal()}',
                    style: TextStyle(color: theme.hintColor),
                  ),
                const SizedBox(height: 24),
                Center(
                  child: ElevatedButton.icon(
                    onPressed: () => showReplyDialog(context),
                    icon: const Icon(Icons.reply),
                    label: const Text('Reply'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
