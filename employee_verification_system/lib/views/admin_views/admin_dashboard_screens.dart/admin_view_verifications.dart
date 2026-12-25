import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewVerificationsScreen extends StatelessWidget {
  const ViewVerificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final firestore = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Verifications'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('verifications')
            .orderBy('submittedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Text(
                'No verifications submitted yet.',
                style: TextStyle(color: textColor),
              ),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final fullName = data['fullName'] ?? 'Unknown';
              final uid = data['uid'] ?? 'Unknown';
              final idNumber = data['idNumber'] ?? 'N/A';
              final department = data['department'] ?? 'N/A';
              final position = data['position'] ?? 'N/A';
              final status = data['status'] ?? 'Unverified';

              Color statusColor;
              switch (status) {
                case 'Approved':
                  statusColor = Colors.green;
                  break;
                case 'Rejected':
                  statusColor = Colors.red;
                  break;
                case 'Pending':
                  statusColor = Colors.orange;
                  break;
                default:
                  statusColor = Colors.grey;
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
                      Text(
                        'Name: $fullName',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('UID: $uid', style: TextStyle(color: textColor)),
                      Text(
                        'ID Number: $idNumber',
                        style: TextStyle(color: textColor),
                      ),
                      Text(
                        'Department: $department',
                        style: TextStyle(color: textColor),
                      ),
                      Text(
                        'Position: $position',
                        style: TextStyle(color: textColor),
                      ),
                      Text(
                        'Status: $status',
                        style: TextStyle(color: statusColor),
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
