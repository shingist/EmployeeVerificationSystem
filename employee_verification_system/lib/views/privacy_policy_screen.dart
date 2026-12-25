import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _policyCard(
            theme,
            icon: Icons.lock,
            title: 'Data Protection',
            description:
                'All personal data is stored securely and only accessible to authorized roles. We use Firebase security rules and encrypted channels.',
          ),
          _policyCard(
            theme,
            icon: Icons.visibility,
            title: 'Access Transparency',
            description:
                'Employees can view their submitted data. HR/Admin access is logged and restricted to verification tasks only.',
          ),
          _policyCard(
            theme,
            icon: Icons.shield,
            title: 'Third-Party Services',
            description:
                'We do not share your data with third parties unless required by law or authorized by the institution.',
          ),
          _policyCard(
            theme,
            icon: Icons.update,
            title: 'Policy Updates',
            description:
                'This policy may be updated periodically. Users will be notified of major changes via system alerts.',
          ),
        ],
      ),
    );
  }

  Widget _policyCard(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String description,
  }) {
    final textColor = theme.textTheme.bodyLarge?.color;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(description, style: TextStyle(color: theme.hintColor)),
        ),
      ),
    );
  }
}
