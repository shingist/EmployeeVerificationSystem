import 'package:employee_verification_system/models/hr_models/notification_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HRNotificationViewModel extends ChangeNotifier {
  final emailController = TextEditingController();
  final messageController = TextEditingController();
  bool isSending = false;

  String? get currentUid => FirebaseAuth.instance.currentUser?.uid;
  String get currentEmail =>
      FirebaseAuth.instance.currentUser?.email ?? 'unknown';

  Stream<List<NotificationModel>> getNotificationsStream() {
    final uid = currentUid;
    if (uid == null) return const Stream.empty();
    return FirebaseFirestore.instance
        .collection('notifications')
        .doc(uid)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return NotificationModel.fromMap(data);
          }).toList(),
        );
  }

  Future<String?> sendNotification() async {
    final email = emailController.text.trim().toLowerCase();
    final message = messageController.text.trim();
    final hrUid = currentUid;

    if (email.isEmpty || message.isEmpty) {
      return 'Please enter both email and message';
    }

    try {
      isSending = true;
      notifyListeners();

      // Query unified users collection
      QuerySnapshot userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        return 'No user found with email: $email';
      }

      final userDoc = userQuery.docs.first;
      final recipientUid = userDoc['recipientEmail'] ?? userDoc.id;

      await FirebaseFirestore.instance
          .collection('notifications')
          .doc(recipientUid)
          .collection('notifications')
          .add({
            'uid': recipientUid,
            'message': message,
            'timestamp': Timestamp.now(),
            'sender': currentEmail,
            'senderUid': hrUid,
            'senderEmail': currentEmail,
            'read': false,
            'status': 'info',
            'category': 'manual',
          });

      emailController.clear();
      messageController.clear();
      return null;
    } catch (e) {
      return 'Error: ${e.toString()}';
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    messageController.dispose();
    super.dispose();
  }
}
