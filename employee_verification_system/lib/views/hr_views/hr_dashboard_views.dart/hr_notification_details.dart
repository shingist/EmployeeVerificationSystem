import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HRNotificationDetailScreen extends StatelessWidget {
  final String uid;
  final String docId;
  final String message;
  final String senderEmail;
  final String senderUid;
  final DateTime? timestamp;

  const HRNotificationDetailScreen({
    super.key,
    required this.uid,
    required this.docId,
    required this.message,
    required this.senderEmail,
    required this.senderUid,
    required this.timestamp,
  });

  Future<void> markAsRead() async {
    await FirebaseFirestore.instance
        .collection('notifications')
        .doc(uid)
        .collection('notifications')
        .doc(docId)
        .update({'read': true});
  }

  @override
  Widget build(BuildContext context) {
    markAsRead();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Detail'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 12),
                Text('From: $senderEmail'),
                if (timestamp != null)
                  Text(
                    'Received: ${timestamp!.toLocal()}',
                    style: const TextStyle(color: Colors.black54),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
