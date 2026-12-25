import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Register user
  Future<String?> registerUser({
    required String email,
    required String password,
    required String role,
    required Map<String, dynamic> otherData,
  }) async {
    try {
      // Create user in Firebase Auth
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Generate employee number if role is 'employee'
      String? employeeNumber;
      if (role.toLowerCase() == "employee") {
        final countSnapshot = await _firestore
            .collection("users")
            .where("role", isEqualTo: "employee")
            .get();

        int count = countSnapshot.docs.length + 1;
        employeeNumber = "EMP${count.toString().padLeft(3, '0')}";
      }

      // Unified Firestore structure
      final userData = {
        "uid": cred.user!.uid,
        "email": email,
        "role": role.toLowerCase(),
        "createdAt": FieldValue.serverTimestamp(),
        if (employeeNumber != null) "employeeNumber": employeeNumber,
        "name": otherData["name"] ?? otherData["fullname"] ?? "",
        if (otherData["surname"] != null) "surname": otherData["surname"],
        if (otherData["phone"] != null) "phone": otherData["phone"],
        if (otherData["department"] != null)
          "department": otherData["department"],
        if (otherData["position"] != null) "position": otherData["position"],
        if (otherData["southAfricanId"] != null ||
            otherData["employeeId"] != null ||
            otherData["idNumber"] != null)
          "southAfricanId":
              otherData["southAfricanId"] ??
              otherData["employeeId"] ??
              otherData["idNumber"],
      };

      await _firestore.collection("users").doc(cred.user!.uid).set(userData);

      return null; // success
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Login user with email + password
  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Logout user
  Future<void> logoutUser() async {
    await _auth.signOut();
  }

  // Reset password using email
  Future<String?> resetPassword(String email) async {
    try {
      if (!_isValidEmail(email)) {
        return "Invalid email format.";
      }

      await _auth.sendPasswordResetEmail(email: email);

      await _firestore.collection("password_resets").add({
        "email": email,
        "timestamp": FieldValue.serverTimestamp(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Helper: Validate email format
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
    return emailRegex.hasMatch(email);
  }
}
