import 'package:employee_verification_system/models/hr_models/employee_verification_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HRDashboardViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String searchQuery = '';
  String selectedDepartment = 'All';
  String selectedPosition = 'All';
  bool showVerified = false;
  int unreadCount = 0;

  List<String> departments = [
    'All',
    'Finance',
    'Legal',
    'ICT',
    'HR',
    'Procurement',
  ];
  List<String> positions = [
    'All',
    'Analyst',
    'Auditor',
    'Manager',
    'Clerk',
    'Developer',
  ];

  String get currentEmail => _auth.currentUser?.email ?? 'unknown';
  String? get currentUid => _auth.currentUser?.uid;

  void updateSearch(String query) {
    searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  void setDepartment(String dept) {
    selectedDepartment = dept;
    notifyListeners();
  }

  void setPosition(String pos) {
    selectedPosition = pos;
    notifyListeners();
  }

  void toggleShowVerified(bool value) {
    showVerified = value;
    notifyListeners();
  }

  Future<void> fetchUnreadCount() async {
    final uid = currentUid;
    if (uid == null) return;

    final snapshot = await _firestore
        .collection('notifications')
        .doc(uid)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .get();

    unreadCount = snapshot.docs.length;
    notifyListeners();
  }

  Future<void> sendNotification(String uid, String message) async {
    await _firestore
        .collection('notifications')
        .doc(uid)
        .collection('notifications')
        .add({
          'uid': uid,
          'message': message,
          'timestamp': Timestamp.now(),
          'sender': 'HR',
          'read': false,
        });
  }

  Future<void> updateStatus(
    String employeeUid,
    String newStatus, {
    String? reason,
  }) async {
    final hrUser = _auth.currentUser;
    final hrEmail = hrUser?.email ?? 'unknown';

    await _firestore.collection('users').doc(employeeUid).update({
      'status': newStatus,
    });
    await _firestore.collection('verifications').doc(employeeUid).update({
      'status': newStatus,
    });

    final employeeSnapshot = await _firestore
        .collection('users')
        .doc(employeeUid)
        .get();
    final data = employeeSnapshot.data() ?? {};

    await _firestore.collection('audit_logs').add({
      'hrUid': hrUser?.uid,
      'hrEmail': hrEmail,
      'employeeUid': employeeUid,
      'employeeEmail': data['email'] ?? '',
      'fullName': data['fullName'] ?? '',
      'idNumber': data['idNumber'] ?? '',
      'action': newStatus,
      'reason': reason ?? '',
      'timestamp': Timestamp.now(),
    });
  }

  Future<List<Map<String, dynamic>>> fetchDocuments(String uid) async {
    final docs = await _firestore
        .collection('verifications')
        .doc(uid)
        .collection('documents')
        .get();
    return docs.docs.map((doc) => doc.data()).toList();
  }

  Stream<List<EmployeeVerification>> get filteredEmployees {
    return _firestore.collection('verifications').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return EmployeeVerification.fromMap(data);
          })
          .where((emp) {
            final idMatch = emp.idNumber.toLowerCase().contains(searchQuery);
            final emailMatch = emp.email
                .toLowerCase()
                .split('@')
                .first
                .contains(searchQuery);
            final deptMatch =
                selectedDepartment == 'All' ||
                emp.department.toLowerCase() ==
                    selectedDepartment.toLowerCase();
            final posMatch =
                selectedPosition == 'All' ||
                emp.position.toLowerCase() == selectedPosition.toLowerCase();
            final statusMatch = showVerified ? emp.status == 'Approved' : true;
            return (idMatch || emailMatch) &&
                deptMatch &&
                posMatch &&
                statusMatch;
          })
          .toList();
    });
  }
}
