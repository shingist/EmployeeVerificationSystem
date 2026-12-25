import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EmployeeSupportRequestsScreen extends StatelessWidget {
  const EmployeeSupportRequestsScreen({super.key});

  void _showReplyDialog(
    BuildContext context,
    String requestId,
    Map<String, dynamic> data,
  ) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final TextEditingController replyController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reply to Support Request'),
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

              final uid = data['uid'];
              final sender =
                  FirebaseAuth.instance.currentUser?.email ?? 'Admin';

              await FirebaseFirestore.instance
                  .collection('support_requests')
                  .doc(requestId)
                  .update({'reply': reply, 'status': 'Responded'});

              await FirebaseFirestore.instance
                  .collection('notifications')
                  .doc(uid)
                  .collection('notifications')
                  .add({
                    'message': 'Support Response: $reply',
                    'sender': sender,
                    'timestamp': Timestamp.now(),
                    'read': false,
                  });

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reply sent and employee notified'),
                ),
              );
            },
            child: const Text('Send Reply'),
          ),
        ],
      ),
    );
  }

  Future<void> _forwardToHR(
    BuildContext context,
    String requestId,
    Map<String, dynamic> data,
  ) async {
    final employeeUid = data['uid'];
    final employeeEmail = data['email'] ?? '';
    final employeeName = data['name'] ?? 'Employee';
    final message = data['message'] ?? '';
    final senderEmail = FirebaseAuth.instance.currentUser?.email ?? 'Admin';
    final senderUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    if (message.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No message to forward')));
      return;
    }

    try {
      final hrSnapshot = await FirebaseFirestore.instance
          .collection('admins')
          .where('role', isEqualTo: 'HR')
          .get();

      if (hrSnapshot.docs.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No HR users found')));
        return;
      }

      for (final hrDoc in hrSnapshot.docs) {
        final hrUid = hrDoc.id;

        await FirebaseFirestore.instance
            .collection('notifications')
            .doc(hrUid)
            .collection('notifications')
            .add({
              'message':
                  'Forwarded Support Request from $employeeName ($employeeEmail):\n\n"$message"',
              'sender': senderEmail,
              'senderEmail': senderEmail,
              'senderUid': senderUid,
              'timestamp': Timestamp.now(),
              'read': false,
            });
      }

      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(employeeUid)
          .collection('notifications')
          .add({
            'message':
                'Your support request has been forwarded to HR for further review.',
            'sender': senderEmail,
            'timestamp': Timestamp.now(),
            'read': false,
          });

      await FirebaseFirestore.instance
          .collection('support_requests')
          .doc(requestId)
          .update({'status': 'Forwarded to HR'});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Issue forwarded to all HR users')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error forwarding: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Support Requests'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('support_requests')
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
                'No support requests found.',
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
              final requestId = doc.id;
              final name = data['name'] ?? 'Unknown';
              final email = data['email'] ?? '';
              final message = data['message'] ?? '';
              final status = data['status'] ?? 'Open';
              final reply = data['reply'];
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
                      const SizedBox(height: 8),
                      if (reply != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(),
                            Text(
                              '💬 Response:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            Text(reply, style: TextStyle(color: textColor)),
                          ],
                        ),
                      const SizedBox(height: 8),
                      if (status == 'Open') ...[
                        ElevatedButton.icon(
                          onPressed: () =>
                              _showReplyDialog(context, requestId, data),
                          icon: const Icon(Icons.reply),
                          label: const Text('Reply'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () =>
                              _forwardToHR(context, requestId, data),
                          icon: const Icon(Icons.forward),
                          label: const Text('Forward to HR'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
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
