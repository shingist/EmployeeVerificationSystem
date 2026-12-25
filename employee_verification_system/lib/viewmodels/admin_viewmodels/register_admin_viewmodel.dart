import 'package:flutter/material.dart';
import 'package:employee_verification_system/services/auth_services.dart';

class RegisterAdminViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final idNumberController = TextEditingController();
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

  Future<String?> registerAdmin() async {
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
      role: "admin",
      otherData: {
        "name": nameController.text.trim(),
        "surname": surnameController.text.trim(),
        "southAfricanId": idNumberController.text.trim(),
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
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
  }
}
