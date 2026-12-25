import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:employee_verification_system/services/auth_services.dart';
import 'package:employee_verification_system/models/user_model.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;
  bool isResetting = false;
  String? error;

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  Future<UserModel?> fetchUser(String email) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .where("email", isEqualTo: email)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return UserModel.fromMap(snapshot.docs.first.data());
  }

  Future<String?> login({required String selectedRole}) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    isLoading = true;
    error = null;
    notifyListeners();

    final user = await fetchUser(email);
    if (user == null) {
      error = "Email not found.";
      isLoading = false;
      notifyListeners();
      return error;
    }

    final normalizedSelected = selectedRole.trim().toLowerCase();
    final normalizedActual = user.role.trim().toLowerCase();

    if (normalizedSelected != normalizedActual) {
      error =
          "Role mismatch. You selected '$selectedRole' but this account is registered as '${user.role}'.";
      isLoading = false;
      notifyListeners();
      return error;
    }

    final res = await _authService.loginUser(email: email, password: password);

    isLoading = false;
    error = res;
    notifyListeners();

    return res;
  }

  Future<String?> resetPassword() async {
    final email = emailController.text.trim();
    if (email.isEmpty) return "Enter your email to reset password.";

    isResetting = true;
    error = null;
    notifyListeners();

    final user = await fetchUser(email);
    if (user == null) {
      error = "Email not found.";
      isResetting = false;
      notifyListeners();
      return error;
    }

    final res = await _authService.resetPassword(user.email);

    isResetting = false;
    error = res;
    notifyListeners();

    return res;
  }

  void disposeControllers() {
    emailController.dispose();
    passwordController.dispose();
  }
}
