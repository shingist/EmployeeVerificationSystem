import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HRSupportRequestsScreen extends StatelessWidget {
  const HRSupportRequestsScreen({super.key});

  void _showReplyDialog(
    BuildContext context,
    String hrUid,
    String requestDocId,
  ) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final TextEditingController replyController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reply to HR Support Request'),
        content: TextField(
          controller: replyController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Type your response here...',
            filled: true,
            fillColor: theme.cardColor,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          style: TextStyle(color: textColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final reply = replyController.text.trim();
              if (reply.isEmpty) return;

              if (hrUid.isEmpty || requestDocId.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Missing data. Cannot send reply.'),
                  ),
                );
                return;
              }

              final sender =
                  FirebaseAuth.instance.currentUser?.email ?? 'Admin';

              await FirebaseFirestore.instance
                  .collection('notifications')
                  .doc(hrUid)
                  .collection('notifications')
                  .add({
                    'message': 'Admin Response: $reply',
                    'sender': sender,
                    'timestamp': Timestamp.now(),
                    'read': false,
                  });

              await FirebaseFirestore.instance
                  .collection('hr_support_requests')
                  .doc(requestDocId)
                  .update({'status': 'Responded'});

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reply sent and status updated')),
              );
            },
            child: const Text('Send Reply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HR Support Requests'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('hr_support_requests')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data!.docs;

          if (requests.isEmpty) {
            return Center(
              child: Text(
                'No HR support requests found.',
                style: TextStyle(color: textColor),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final doc = requests[index];
              final data = doc.data() as Map<String, dynamic>;

              final requestDocId = doc.id;
              final hrUid = data['uid'] ?? '';
              final name = data['name'] ?? 'Unknown';
              final email = data['email'] ?? '';
              final message = data['message'] ?? '';
              final status = data['status'] ?? 'Open';
              final timestamp = (data['timestamp'] as Timestamp?)?.toDate();

              final statusColor = status == 'Open'
                  ? theme.colorScheme.error
                  : Colors.green;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 2,
                color: theme.cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      Text(
                        email,
                        style: TextStyle(color: theme.colorScheme.secondary),
                      ),
                      const SizedBox(height: 8),
                      Text(message, style: TextStyle(color: textColor)),
                      const SizedBox(height: 8),
                      Text(
                        'Status: $status',
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (timestamp != null)
                        Text(
                          'Submitted: ${timestamp.toLocal()}',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (status == 'Open')
                        ElevatedButton.icon(
                          onPressed: () =>
                              _showReplyDialog(context, hrUid, requestDocId),
                          icon: const Icon(Icons.reply),
                          label: const Text('Reply to HR'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
