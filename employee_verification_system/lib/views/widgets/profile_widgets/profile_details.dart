import 'package:employee_verification_system/models/profile_model.dart';
import 'package:flutter/material.dart';

class ProfileDetails extends StatelessWidget {
  final UserModel user;

  const ProfileDetails({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final textColor = theme.textTheme.bodyLarge?.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ID Number: ${user.idNumber}',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Role: ${user.role}',
          style: TextStyle(fontSize: 16, color: theme.colorScheme.secondary),
        ),
        const SizedBox(height: 20),
        Text(
          'Email: ${user.email}',
          style: TextStyle(fontSize: 16, color: textColor),
        ),
        const SizedBox(height: 6),
        Text(
          'Phone: ${user.phoneNumber}',
          style: TextStyle(fontSize: 16, color: textColor),
        ),
      ],
    );
  }
}
