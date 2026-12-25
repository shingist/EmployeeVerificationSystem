import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AdminAuditLogsScreen extends StatelessWidget {
  const AdminAuditLogsScreen({super.key});

  String formatDateTime(DateTime dateTime) {
    return DateFormat('EEEE, dd MMMM yyyy • hh:mm a').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: const Text('Audit Logs'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('audit_logs')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final logs = snapshot.data!.docs;

          if (logs.isEmpty) {
            return Center(
              child: Text(
                'No audit logs found.',
                style: TextStyle(color: textColor),
              ),
            );
          }

          return ListView.builder(
            itemCount: logs.length,
            itemBuilder: (context, index) {
              final data = logs[index].data() as Map<String, dynamic>;
              final fullName = data['fullName'] ?? 'Unknown';
              final uid = data['employeeUid'] ?? 'N/A';
              final idNumber = data['idNumber'] ?? 'N/A';
              final email = data['employeeEmail'] ?? 'N/A';
              final hrEmail = data['hrEmail'] ?? 'Unknown';
              final action = data['action'] ?? 'Pending';
              final reason = data['reason'] ?? '';
              final timestamp = (data['timestamp'] as Timestamp).toDate();

              IconData icon;
              Color color;

              switch (action) {
                case 'Approved':
                  icon = Icons.check_circle;
                  color = Colors.green;
                  break;
                case 'Rejected':
                  icon = Icons.cancel;
                  color = Colors.red;
                  break;
                default:
                  icon = Icons.info;
                  color = Colors.orange;
              }

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                elevation: 3,
                color: theme.cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(icon, color: color),
                          const SizedBox(width: 8),
                          Text(
                            action,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        fullName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: textColor,
                        ),
                      ),
                      Text('UID: $uid', style: TextStyle(color: textColor)),
                      Text(
                        'ID Number: $idNumber',
                        style: TextStyle(color: textColor),
                      ),
                      Text('Email: $email', style: TextStyle(color: textColor)),
                      const SizedBox(height: 8),
                      Text(
                        'By: $hrEmail',
                        style: TextStyle(color: theme.colorScheme.primary),
                      ),
                      Text(
                        'Date: ${formatDateTime(timestamp)}',
                        style: TextStyle(color: theme.colorScheme.secondary),
                      ),
                      if (reason.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Reason: $reason',
                          style: TextStyle(color: textColor),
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
