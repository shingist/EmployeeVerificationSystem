import 'package:employee_verification_system/views/employee_views/employee_settings_views/authentication_rules.dart';
import 'package:employee_verification_system/views/employee_views/employee_settings_views/data_backup.dart';
import 'package:employee_verification_system/views/employee_views/employee_settings_views/language_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_settings_views/notification_preferences.dart';
import 'package:employee_verification_system/views/employee_views/employee_settings_views/system_info.dart';
import 'package:employee_verification_system/views/employee_views/employee_settings_views/theme_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/support_help_screen.dart';
import 'package:employee_verification_system/views/widgets/profile_widgets/profile_image.dart';
import 'package:employee_verification_system/views/widgets/signout_handler.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EmployeeSettingsScreen extends StatefulWidget {
  const EmployeeSettingsScreen({super.key});

  @override
  State<EmployeeSettingsScreen> createState() => _EmployeeSettingsScreenState();
}

class _EmployeeSettingsScreenState extends State<EmployeeSettingsScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? userData;

  @override
  void initState() {
    super.initState();
    fetchUserDetails();
  }

  Future<void> fetchUserDetails() async {
    if (user?.uid == null) return;
    final snapshot = await firestore.collection('users').doc(user!.uid).get();
    setState(() {
      userData = snapshot.data();
    });
  }

  void sendPasswordResetEmail() async {
    if (user?.email != null) {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: user!.email!);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset email sent')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: userData == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _profileCard(theme),
                const SizedBox(height: 16),
                _settingsCard(
                  theme,
                  icon: Icons.security,
                  title: 'Authentication Rules',
                  subtitle: 'Password reset, login methods, and session limits',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AuthenticationRulesScreen(),
                      ),
                    );
                  },
                ),

                _settingsCard(
                  theme,
                  icon: Icons.language,
                  title: 'Language & Localization',
                  subtitle: 'Select preferred language and region',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => LanguageLocalizationScreen(),
                      ),
                    );
                  },
                ),
                _settingsCard(
                  theme,
                  icon: Icons.palette,
                  title: 'Theme & Branding',
                  subtitle: 'View current app theme and branding',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ThemeBrandingScreen(),
                      ),
                    );
                  },
                ),
                _settingsCard(
                  theme,
                  icon: Icons.notifications,
                  title: 'Notification Preferences',
                  subtitle: 'Manage alerts and reminders',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NotificationPreferencesScreen(),
                      ),
                    );
                  },
                ),
                _settingsCard(
                  theme,
                  icon: Icons.backup,
                  title: 'Data Backup & Export',
                  subtitle: 'Export your profile and verification history',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DataBackupExportScreen(),
                      ),
                    );
                  },
                ),
                _settingsCard(
                  theme,
                  icon: Icons.info,
                  title: 'System Info & Version',
                  subtitle: 'App Version: 1.3.0 • Updated: 14 Oct 2025',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SystemInfoScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _settingsCard(
                  theme,
                  icon: Icons.support_agent,
                  title: 'Help & Support',
                  subtitle: 'Contact support or submit a request',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SupportHelpScreen(),
                      ),
                    );
                  },
                ),
                _settingsCard(
                  theme,
                  icon: Icons.logout,
                  title: 'Sign Out',
                  subtitle: 'Log out of your account',
                  onTap: () async {
                    Navigator.pop(context);
                    await handleSignOut(context);
                  },
                ),
              ],
            ),
    );
  }

  Widget _profileCard(ThemeData theme) {
    final textColor = theme.textTheme.bodyLarge?.color;
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            ProfileImage(),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${userData?['name'] ?? ''} ${userData?['surname'] ?? ''}'.trim().isEmpty
                        ? 'Employee'
                        : '${userData?['name'] ?? ''} ${userData?['surname'] ?? ''}'.trim(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(color: theme.colorScheme.secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingsCard(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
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
        subtitle: Text(subtitle, style: TextStyle(color: theme.hintColor)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
