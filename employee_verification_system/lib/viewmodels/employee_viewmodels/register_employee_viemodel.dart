import 'package:flutter/material.dart';
import 'package:employee_verification_system/services/auth_services.dart';

class RegisterEmployeeViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();

  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final employeeIdController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  String? selectedDepartment;
  String? selectedPosition;

  bool agreedToTerms = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool isLoading = false;
  String? error;

  final List<String> departments = [
    'Budget Office',
    'Public Finance',
    'Economic Policy',
    'Asset and Liability Management',
    'Financial Accounting',
    'Supply Chain Management',
    'Intergovernmental Relations',
    'Tax Policy',
    'International Economic Policy',
    'Corporate Services',
    'Internal Audit',
    'Information Technology',
    'Human Resources',
    'Legal Services',
  ];

  final List<String> positions = [
    'Director',
    'Deputy Director',
    'Chief Financial Officer',
    'Financial Analyst',
    'Budget Analyst',
    'Supply Chain Officer',
    'Internal Auditor',
    'IT Systems Administrator',
    'HR Practitioner',
    'Legal Advisor',
    'Economist',
    'Tax Specialist',
    'Administrative Officer',
    'Senior Clerk',
    'Data Analyst',
    'Developer',
  ];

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

  void setDepartment(String? value) {
    selectedDepartment = value;
    notifyListeners();
  }

  void setPosition(String? value) {
    selectedPosition = value;
    notifyListeners();
  }

  Future<String?> registerEmployee() async {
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
      role: "employee",
      otherData: {
        "name": nameController.text.trim(),
        "surname": surnameController.text.trim(),
        "southAfricanId": employeeIdController.text.trim(),
        "department": selectedDepartment ?? '',
        "position": selectedPosition ?? '',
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
    employeeIdController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
  }
}
