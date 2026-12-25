import 'package:employee_verification_system/viewmodels/hr_viewmodels/hr_settings_viewmodel.dart';
import 'package:employee_verification_system/views/admin_views/admin_settings/system_info_screen.dart';
import 'package:employee_verification_system/views/privacy_policy_screen.dart';
import 'package:employee_verification_system/views/terms_and_conditions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HrSettingsScreen extends StatelessWidget {
  const HrSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<HrSettingsViewModel>(context);
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _settingsCard(
            theme,
            icon: Icons.visibility,
            title: 'Show Employee Roles',
            subtitle: 'Toggle visibility of employee roles in dashboards',
            trailing: Switch(
              value: vm.showRoles,
              onChanged: vm.toggleShowRoles,
            ),
          ),
          _settingsCard(
            theme,
            icon: Icons.notifications_active,
            title: 'Enable Alerts',
            subtitle: 'Receive notifications for new submissions and replies',
            trailing: Switch(
              value: vm.notificationsEnabled,
              onChanged: vm.toggleNotifications,
            ),
          ),
          _settingsCard(
            theme,
            icon: Icons.lock_clock,
            title: 'Auto-lock',
            subtitle: 'Secure session after 5 minutes of inactivity',
            trailing: Switch(
              value: vm.autoLockEnabled,
              onChanged: vm.toggleAutoLock,
            ),
          ),
          _dropdownCard(
            theme,
            icon: Icons.file_download,
            title: 'Export Format',
            subtitle: 'Choose preferred format for data exports',
            value: vm.exportFormat,
            items: vm.exportOptions,
            onChanged: vm.setExportFormat,
          ),
          _dropdownCard(
            theme,
            icon: Icons.language,
            title: 'Language Preference',
            subtitle: 'Select your preferred interface language',
            value: vm.selectedLanguage,
            items: vm.languages,
            onChanged: vm.setLanguage,
          ),
          _settingsCard(
            theme,
            icon: Icons.privacy_tip,
            title: 'Privacy Policy',
            subtitle: 'View how user data is handled and protected',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
            ),
          ),
          _settingsCard(
            theme,
            icon: Icons.description,
            title: 'Terms & Conditions',
            subtitle: 'Review system usage terms and responsibilities',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TermsAndConditionsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _settingsCard(
            theme,
            icon: Icons.info,
            title: 'System Info & Version',
            subtitle: 'App Version: 1.3.0 • Updated: 15 October 2025',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SystemInfoScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsCard(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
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
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Widget _dropdownCard(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required void Function(String) onChanged,
  }) {
    final textColor = theme.textTheme.bodyLarge?.color;
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: theme.hintColor)),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: value,
              items: items
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (val) => onChanged(val!),
              decoration: InputDecoration(
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              style: TextStyle(color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}
