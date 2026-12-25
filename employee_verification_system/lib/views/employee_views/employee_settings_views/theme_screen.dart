import 'package:flutter/material.dart';

class ThemeBrandingScreen extends StatelessWidget {
  const ThemeBrandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme & Branding'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Current Theme: Government Indigo',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Text(
              'Branding Elements:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              '• Logo: National Treasury\n• Color Scheme: Indigo & White\n• Font: Roboto',
            ),
            SizedBox(height: 24),
            Text('Note: Theme is managed by Admin.'),
          ],
        ),
      ),
    );
  }
}
