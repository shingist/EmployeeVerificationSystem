import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  bool emailAlerts = true;
  bool statusUpdates = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _loading = false);
      return;
    }

    final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final preferences = snapshot.data()?['notificationPreferences'] as Map<String, dynamic>?;
    if (preferences != null) {
      emailAlerts = preferences['emailAlerts'] as bool? ?? true;
      statusUpdates = preferences['statusUpdates'] as bool? ?? true;
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _savePreferences() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection('users').doc(uid).set(
      {
        'notificationPreferences': {
          'emailAlerts': emailAlerts,
          'statusUpdates': statusUpdates,
        }
      },
      SetOptions(merge: true),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification preferences saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Email Alerts'),
              value: emailAlerts,
              onChanged: (val) => setState(() => emailAlerts = val),
            ),
            SwitchListTile(
              title: const Text('Status Update Notifications'),
              value: statusUpdates,
              onChanged: (val) => setState(() => statusUpdates = val),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _savePreferences,
              icon: const Icon(Icons.save),
              label: const Text('Save Preferences'),
            ),
          ],
        ),
      ),
    );
  }
}
