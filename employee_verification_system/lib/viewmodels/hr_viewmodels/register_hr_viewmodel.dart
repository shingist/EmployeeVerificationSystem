import 'package:flutter/material.dart';
import 'package:employee_verification_system/services/auth_services.dart';

class RegisterHRViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final idNumberController = TextEditingController();
  final departmentController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool agreedToTerms = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;
  String? error;

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword = !obscureConfirmPassword;
    notifyListeners();
  }

  void setAgreedToTerms(bool value) {
    agreedToTerms = value;
    notifyListeners();
  }

  Future<String?> registerHR() async {
    if (!agreedToTerms) return "You must agree to the terms.";
    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      return "Passwords do not match.";
    }

    isLoading = true;
    error = null;
    notifyListeners();

    final res = await _authService.registerUser(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      role: "hr",
      otherData: {
        "name": nameController.text.trim(),
        "surname": surnameController.text.trim(),
        "southAfricanId": idNumberController.text.trim(),
        if (departmentController.text.isNotEmpty)
          "department": departmentController.text.trim(),
        "phone": phoneController.text.trim(),
      },
    );

    isLoading = false;
    error = res;
    notifyListeners();

    return res;
  }

  void disposeControllers() {
    nameController.dispose();
    surnameController.dispose();
    idNumberController.dispose();
    departmentController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
  }
}
