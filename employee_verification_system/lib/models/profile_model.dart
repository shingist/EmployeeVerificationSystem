import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String idNumber;
  final String role;
  final String email;
  final String phoneNumber;
  final String? imagePath;

  UserModel({
    required this.idNumber,
    required this.role,
    required this.email,
    required this.phoneNumber,
    this.imagePath,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      idNumber: data['southAfricanId'] ?? data['idNumber'] ?? '',
      role: data['role'] ?? 'Employee',
      email: data['email'] ?? '',
      phoneNumber: data['phone'] ?? data['contact'] ?? '',
    );
  }
}
