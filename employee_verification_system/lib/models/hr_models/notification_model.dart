import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String message;
  final String senderEmail;
  final String senderUid;
  final DateTime timestamp;

  NotificationModel({
    required this.message,
    required this.senderEmail,
    required this.senderUid,
    required this.timestamp,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> data) {
    return NotificationModel(
      message: data['message'] ?? '',
      senderEmail: data['senderEmail'] ?? data['sender'] ?? 'Unknown',
      senderUid: data['senderUid'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
