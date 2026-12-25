import 'package:employee_verification_system/services/auth_services.dart';
import 'package:employee_verification_system/utils/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:employee_verification_system/views/login_screen.dart';

Future<void> handleSignOut(BuildContext context) async {
  final authService = AuthService();

  try {
    ThemeController.toggleDarkMode(false);

    await authService.logoutUser();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (route) => false,
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error signing out: ${e.toString()}")),
    );
  }
}
