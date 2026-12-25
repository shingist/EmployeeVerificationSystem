import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:employee_verification_system/models/profile_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileViewModel extends ChangeNotifier {
  UserModel? _user;
  UserModel? get user => _user;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> loadUserProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await _firestore.collection('users').doc(uid).get();
    if (snapshot.exists) {
      _user = UserModel.fromFirestore(snapshot);
      notifyListeners();
    }
  }

  Future<void> updateUser(
    String idNumber,
    String role,
    String email,
    String phoneNumber,
  ) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    //Update Firestore
    final snapshot = await _firestore.collection('users').doc(uid).get();
    if (snapshot.exists) {
      await _firestore.collection('users').doc(uid).update({
        'southAfricanId': idNumber,
        'role': role.toLowerCase(),
        'email': email,
        'phone': phoneNumber,
      });

      //update local state too
      _user = UserModel(
        idNumber: idNumber,
        role: role,
        email: email,
        phoneNumber: phoneNumber,
      );
      notifyListeners();
    }
  }
}
