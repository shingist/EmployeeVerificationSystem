import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/employee_dashboard_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/submit_support_screen.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportHelpScreen extends StatelessWidget {
  const SupportHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        title: const Text('Support & Help'),
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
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
              'If you’re experiencing issues with verification, document upload, or account access, please review the tips below or contact support.',
              style: TextStyle(fontSize: 16, color: textColor),
            ),
            const SizedBox(height: 24),
            Text(
              '📌 Common Issues & Solutions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            _buildTip(
              context,
              'My verification status is stuck on "Pending"',
              'HR/Admin may still be reviewing your submission. If it’s been more than 48 hours, contact support.',
            ),
            _buildTip(
              context,
              'I submitted incorrect details',
              'Go to View Status → Re-Submit Verification to correct your information.',
            ),
            _buildTip(
              context,
              'I can’t upload documents',
              'Ensure your files are under 5MB and in PDF or JPG format. Try again or contact support.',
            ),
            const SizedBox(height: 24),
            Text(
              '📞 Contact Support',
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
                'support@verification.gov.za',
                style: TextStyle(color: textColor),
              ),
              subtitle: Text(
                'Email us for technical or account issues',
                style: TextStyle(color: theme.colorScheme.secondary),
              ),
              onTap: () async {
                final uri = Uri.parse('mailto:support@verification.gov.za');
                if (!await launchUrl(uri)) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Unable to open the email app.')),
                  );
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.phone, color: theme.colorScheme.primary),
              title: Text(
                '+27 800 123 456',
                style: TextStyle(color: textColor),
              ),
              subtitle: Text(
                'Weekdays 8:00–17:00',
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
                    builder: (context) => const SubmitSupportRequestScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.feedback),
              label: const Text('Submit a Support Request'),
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
