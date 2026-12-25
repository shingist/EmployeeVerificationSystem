import 'package:flutter/material.dart';

class AuthenticationRulesScreen extends StatelessWidget {
  const AuthenticationRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Authentication Rules'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: const [
            Text(
              'Password Policy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• Minimum 8 characters\n• Must include numbers and symbols\n• Reset every 90 days',
            ),
            SizedBox(height: 24),
            Text(
              'Session Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• Auto logout after 15 minutes of inactivity\n• Single active session per user',
            ),
          ],
        ),
      ),
    );
  }
}
