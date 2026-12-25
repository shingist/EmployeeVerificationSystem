import 'package:employee_verification_system/models/hr_models/verification_records_model.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HRVerificationsViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<VerificationRecord>> get verificationsStream {
    return _firestore
        .collection('verifications')
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return VerificationRecord.fromMap(data);
          }).toList();
        });
  }
}
