import 'package:employee_verification_system/views/admin_views/admin_settings/authentication_settings_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_settings/backup_export_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_settings/language_settings_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_settings/notification_settings_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_settings/role_permission_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_settings/system_info_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_settings/theme_branding_screen.dart';
import 'package:flutter/material.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'System Configuration',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),

          _buildSettingTile(
            context: context,
            icon: Icons.security,
            title: 'Authentication Rules',
            subtitle: 'Manage password policies and login requirements',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AuthenticationSettingsScreen(),
              ),
            ),
          ),

          _buildSettingTile(
            context: context,
            icon: Icons.account_tree,
            title: 'Role & Permission Management',
            subtitle: 'Define access levels for Admin, HR, and Employees',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RolePermissionScreen()),
            ),
          ),

          _buildSettingTile(
            context: context,
            icon: Icons.language,
            title: 'Language & Localization',
            subtitle: 'Set default language and regional formats',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LanguageSettingsScreen()),
            ),
          ),

          _buildSettingTile(
            context: context,
            icon: Icons.palette,
            title: 'Theme & Branding',
            subtitle: 'Customize colors, logos, and system identity',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ThemeBrandingScreen()),
            ),
          ),

          _buildSettingTile(
            context: context,
            icon: Icons.notifications,
            title: 'Notification Preferences',
            subtitle: 'Configure system alerts and email templates',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const NotificationSettingsScreen(),
              ),
            ),
          ),

          _buildSettingTile(
            context: context,
            icon: Icons.backup,
            title: 'Data Backup & Export',
            subtitle: 'Manage data retention and export formats',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BackupExportScreen()),
            ),
          ),

          _buildSettingTile(
            context: context,
            icon: Icons.info_outline,
            title: 'System Info & Version',
            subtitle: 'View system version and update history',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SystemInfoScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      color: theme.cardColor,
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        ),
        trailing: Icon(Icons.chevron_right, color: theme.colorScheme.primary),
        onTap: onTap,
      ),
    );
  }
}
