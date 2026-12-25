import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthenticationSettingsScreen extends StatefulWidget {
  const AuthenticationSettingsScreen({super.key});

  @override
  State<AuthenticationSettingsScreen> createState() =>
      _AuthenticationSettingsScreenState();
}

class _AuthenticationSettingsScreenState
    extends State<AuthenticationSettingsScreen> {
  bool _requireStrongPassword = true;
  int _maxLoginAttempts = 5;
  String _sessionTimeout = '30 minutes';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final snapshot = await FirebaseFirestore.instance.collection('system_settings').doc('authentication').get();
    final data = snapshot.data();
    if (data == null) return;
    setState(() {
      _requireStrongPassword = data['requireStrongPassword'] as bool? ?? true;
      _maxLoginAttempts = data['maxLoginAttempts'] as int? ?? 5;
      _sessionTimeout = data['sessionTimeout']?.toString() ?? '30 minutes';
    });
  }

  Future<void> _saveSettings() async {
    await FirebaseFirestore.instance.collection('system_settings').doc('authentication').set({
      'requireStrongPassword': _requireStrongPassword,
      'maxLoginAttempts': _maxLoginAttempts,
      'sessionTimeout': _sessionTimeout,
      'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Authentication settings saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Authentication Rules'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configure password strength, login attempts, and session timeout.',
              style: TextStyle(fontSize: 16, color: textColor),
            ),
            const SizedBox(height: 20),

            SwitchListTile(
              title: Text(
                'Require Strong Passwords',
                style: TextStyle(color: textColor),
              ),
              value: _requireStrongPassword,
              onChanged: (val) => setState(() => _requireStrongPassword = val),
              activeColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),
            Text(
              'Max Login Attempts',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            DropdownButton<int>(
              value: _maxLoginAttempts,
              items: [3, 5, 7, 10]
                  .map(
                    (attempts) => DropdownMenuItem(
                      value: attempts,
                      child: Text(
                        '$attempts attempts',
                        style: TextStyle(color: textColor),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _maxLoginAttempts = val);
                }
              },
              dropdownColor: theme.cardColor,
              iconEnabledColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),
            Text(
              'Session Timeout',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _sessionTimeout,
              items: ['15 minutes', '30 minutes', '1 hour', '2 hours']
                  .map(
                    (timeout) => DropdownMenuItem(
                      value: timeout,
                      child: Text(timeout, style: TextStyle(color: textColor)),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _sessionTimeout = val);
                }
              },
              dropdownColor: theme.cardColor,
              iconEnabledColor: theme.colorScheme.primary,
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
