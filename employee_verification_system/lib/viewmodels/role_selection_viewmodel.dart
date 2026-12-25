import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/register_employee_screen.dart';
import 'package:employee_verification_system/views/hr_views/hr_dashboard_views.dart/register_hr_screen.dart';
import 'package:flutter/material.dart';

class RoleSelectionViewModel extends ChangeNotifier {
  final List<String> roles = ['Employee', 'HR'];
  String _selectedRole = 'Employee';

  String get selectedRole => _selectedRole;

  void setSelectedRole(String role) {
    _selectedRole = role;
    notifyListeners();
  }

  void navigateToRoleScreen(BuildContext context) {
    switch (_selectedRole) {
      case 'Employee':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RegisterEmployeeScreen()),
        );
        break;
      case 'HR':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => RegisterHRScreen()),
        );
        break;
    }
  }
}
