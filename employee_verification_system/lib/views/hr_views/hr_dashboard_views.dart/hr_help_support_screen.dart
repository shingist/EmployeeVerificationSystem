import 'package:flutter/material.dart';
import 'package:employee_verification_system/views/hr_views/hr_dashboard_views.dart/hr_submit_support_screen.dart';

class HRHelpSupportScreen extends StatelessWidget {
  const HRHelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support & Help'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            Text(
              'Need assistance?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'If you’re experiencing issues with verifying employees, accessing documents, or system errors, please review the tips below or submit a request to Admin.',
              style: TextStyle(fontSize: 16, color: textColor),
            ),
            const SizedBox(height: 24),
            Text(
              '📌 Common HR Issues & Solutions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            _buildTip(
              context,
              'I can’t view uploaded documents',
              'Ensure the employee has submitted them. If the issue persists, contact Admin.',
            ),
            _buildTip(
              context,
              'Verification status not updating',
              'Try refreshing the dashboard. If still stuck, submit a support request.',
            ),
            _buildTip(
              context,
              'Audit logs not recording actions',
              'Check your internet connection. If logs are missing, escalate to Admin.',
            ),
            const SizedBox(height: 24),
            Text(
              '📞 Contact Admin',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: Icon(Icons.email, color: theme.colorScheme.primary),
              title: Text(
                'admin@verification.gov.za',
                style: TextStyle(color: textColor),
              ),
              subtitle: Text(
                'Use Submit Request to escalate issues',
                style: TextStyle(color: theme.colorScheme.secondary),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '🛠 Still stuck?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HRSubmitSupportScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.feedback),
              label: const Text('Submit Support Request'),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(BuildContext context, String title, String description) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: Icon(Icons.help_outline, color: theme.colorScheme.secondary),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        ),
        subtitle: Text(description, style: TextStyle(color: textColor)),
        tileColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
