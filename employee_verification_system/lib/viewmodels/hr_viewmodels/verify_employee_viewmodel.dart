import 'package:employee_verification_system/models/hr_models/employee_verification_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VerifyEmployeesViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String searchQuery = '';
  bool showVerified = false;

  void updateSearch(String query) {
    searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void toggleShowVerified(bool value) {
    showVerified = value;
    notifyListeners();
  }

  Stream<List<EmployeeVerification>> get filteredEmployees {
    return _firestore.collection('verifications').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return EmployeeVerification.fromMap(data);
          })
          .where((employee) {
            final idMatch = employee.idNumber.toLowerCase().contains(
              searchQuery,
            );
            final emailMatch = employee.email
                .toLowerCase()
                .split('@')
                .first
                .contains(searchQuery);
            final statusMatch = showVerified
                ? employee.status == 'Approved'
                : true;
            return (idMatch || emailMatch) && statusMatch;
          })
          .toList();
    });
  }

  Future<void> updateStatus(
    String verificationUid,
    String newStatus, {
    String? reason,
  }) async {
    final hrUser = _auth.currentUser;
    final hrEmail = hrUser?.email ?? 'unknown';

    await _firestore.collection('verifications').doc(verificationUid).update({
      'status': newStatus,
    });

    final employeeSnapshot = await _firestore
        .collection('verifications')
        .doc(verificationUid)
        .get();
    final data = employeeSnapshot.data() ?? {};

    await _firestore.collection('audit_logs').add({
      'hrUid': hrUser?.uid,
      'hrEmail': hrEmail,
      'employeeUid': verificationUid,
      'employeeEmail': data['email'] ?? '',
      'fullName': data['fullName'] ?? '',
      'idNumber': data['idNumber'] ?? '',
      'action': newStatus,
      'reason': reason ?? '',
      'timestamp': Timestamp.now(),
    });
  }

  Future<void> sendNotification(String verificationUid, String message) async {
    try {
      final hrUser = _auth.currentUser;
      final hrEmail = hrUser?.email ?? 'unknown';

      // Get employee email from verification record
      final verificationSnapshot = await _firestore
          .collection('verifications')
          .doc(verificationUid)
          .get();
      final verificationData = verificationSnapshot.data();
      if (verificationData == null || !verificationData.containsKey('email')) {
        throw Exception('No email found in verification record.');
      }

      final employeeEmail = verificationData['email'].toString().toLowerCase();

      // Find user in 'users' collection with matching email and role
      final userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: employeeEmail)
          .where('role', isEqualTo: 'employee')
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        throw Exception('No employee user found with email: $employeeEmail');
      }

      final userDoc = userQuery.docs.first;
      final employeeUid = userDoc.data().containsKey('uid')
          ? userDoc['uid']
          : userDoc.id;

      // Send notification
      await _firestore
          .collection('notifications')
          .doc(employeeUid)
          .collection('notifications')
          .add({
            'uid': employeeUid,
            'message': message,
            'timestamp': Timestamp.now(),
            'sender': hrEmail,
            'senderUid': hrUser?.uid,
            'senderEmail': hrEmail,
            'read': false,
            'status': 'urgent',
            'category': 'document',
          });
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchDocuments(
    String verificationUid,
  ) async {
    final docs = await _firestore
        .collection('verifications')
        .doc(verificationUid)
        .collection('documents')
        .get();
    return docs.docs.map((doc) => doc.data()).toList();
  }
}
