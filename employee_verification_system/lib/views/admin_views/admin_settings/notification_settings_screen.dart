import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _alertsEnabled = true;
  bool _emailEnabled = true;
  String _selectedChannel = 'Email';
  final TextEditingController _emailSubjectController = TextEditingController(
    text: 'Employee Verification Update',
  );

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final snapshot = await FirebaseFirestore.instance.collection('system_settings').doc('notifications').get();
    final data = snapshot.data();
    if (data == null) return;
    setState(() {
      _alertsEnabled = data['alertsEnabled'] as bool? ?? true;
      _emailEnabled = data['emailEnabled'] as bool? ?? true;
      _selectedChannel = data['channel']?.toString() ?? 'Email';
      _emailSubjectController.text = data['emailSubject']?.toString() ?? 'Employee Verification Update';
    });
  }

  Future<void> _saveSettings() async {
    await FirebaseFirestore.instance.collection('system_settings').doc('notifications').set({
      'alertsEnabled': _alertsEnabled,
      'emailEnabled': _emailEnabled,
      'channel': _selectedChannel,
      'emailSubject': _emailSubjectController.text.trim(),
      'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification settings saved')),
    );
  }

  @override
  void dispose() {
    _emailSubjectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configure alerts, email templates, and notification channels.',
              style: TextStyle(fontSize: 16, color: textColor),
            ),
            const SizedBox(height: 20),

            SwitchListTile(
              title: Text(
                'Enable System Alerts',
                style: TextStyle(color: textColor),
              ),
              value: _alertsEnabled,
              onChanged: (value) => setState(() => _alertsEnabled = value),
              activeColor: theme.colorScheme.primary,
            ),

            SwitchListTile(
              title: Text(
                'Enable Email Notifications',
                style: TextStyle(color: textColor),
              ),
              value: _emailEnabled,
              onChanged: (value) => setState(() => _emailEnabled = value),
              activeColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),

            Text(
              'Select Notification Channel',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _selectedChannel,
              items: ['Email', 'SMS', 'In-App']
                  .map(
                    (channel) => DropdownMenuItem(
                      value: channel,
                      child: Text(channel, style: TextStyle(color: textColor)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedChannel = value);
                }
              },
              dropdownColor: theme.cardColor,
              iconEnabledColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),

            Text(
              'Customize Email Subject',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _emailSubjectController,
              decoration: InputDecoration(
                hintText: 'Enter subject line',
                filled: true,
                fillColor: theme.cardColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: theme.colorScheme.primary),
                ),
              ),
              style: TextStyle(color: textColor),
            ),

            const SizedBox(height: 30),

            Center(
              child: ElevatedButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save),
                label: const Text('Save Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
