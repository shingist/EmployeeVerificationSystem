import 'package:flutter/material.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms & Conditions'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _termsCard(
            theme,
            icon: Icons.rule,
            title: 'Usage Agreement',
            description:
                'By using this system, you agree to comply with all verification procedures, data accuracy standards, and role-based access policies.',
          ),
          _termsCard(
            theme,
            icon: Icons.security,
            title: 'Security Compliance',
            description:
                'Users must not share login credentials. All activity is monitored for compliance with government and institutional standards.',
          ),
          _termsCard(
            theme,
            icon: Icons.warning,
            title: 'Misuse & Violations',
            description:
                'Any attempt to falsify data, impersonate another user, or bypass verification protocols may result in suspension or legal action.',
          ),
          _termsCard(
            theme,
            icon: Icons.verified_user,
            title: 'Verification Responsibility',
            description:
                'Employees are responsible for submitting accurate documents. HR/Admin must verify with integrity and transparency.',
          ),
        ],
      ),
    );
  }

  Widget _termsCard(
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
