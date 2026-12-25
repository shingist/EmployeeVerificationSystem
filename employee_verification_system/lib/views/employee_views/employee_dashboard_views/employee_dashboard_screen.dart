import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/document_upload_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/details_submission_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/employee_notifications_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/employee_settings_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/support_help_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/view_status_screen.dart';
import 'package:employee_verification_system/views/profile_screen.dart';
import 'package:employee_verification_system/views/widgets/profile_widgets/profile_image.dart';
import 'package:employee_verification_system/views/widgets/signout_handler.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EmployeeDashboardScreen extends StatefulWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  State<EmployeeDashboardScreen> createState() =>
      _EmployeeDashboardScreenState();
}

class _EmployeeDashboardScreenState extends State<EmployeeDashboardScreen> {
  late TimeOfDay _currentTime;
  Timer? _timer;

  int unreadCount = 0;
  String userName = "Employee";
  String email = "";

  @override
  void initState() {
    super.initState();
    _currentTime = TimeOfDay.now();
    _startClock();
    fetchUserInfo();
    fetchUnreadCount();
  }

  void _startClock() {
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {
        _currentTime = TimeOfDay.now();
      });
    });
  }

  void fetchUserInfo() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      email = user.email ?? "";
      userName = email.isNotEmpty ? email.split('@')[0] : "Employee";
      setState(() {});
    }
  }

  Future<void> fetchUnreadCount() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .where('recipientUid', isEqualTo: uid)
        .where('read', isEqualTo: false)
        .get();

    setState(() {
      unreadCount = snapshot.docs.length;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  void _showVerificationDialog(String uid) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Start Verification'),
        content: const Text(
          'Do you want to begin submitting your employment details?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailsSubmissionScreen(uid: uid),
                ),
              );
            },
            child: const Text('Proceed'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final uid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: theme.colorScheme.primary),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileImage(),
                    const SizedBox(height: 8),
                    Text(
                      "Welcome, $userName",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                    Text(
                      email,
                      style: TextStyle(color: theme.colorScheme.onPrimary),
                    ),
                    const SizedBox(height: 12),
                    // Optional: Add more scrollable content here
                    Text(
                      "Your role: Employee",
                      style: TextStyle(color: theme.colorScheme.onPrimary),
                    ),
                    Text(
                      "Status: Active",
                      style: TextStyle(color: theme.colorScheme.onPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Last login: ${DateTime.now().toLocal().toString().split('.')[0]}",
                      style: TextStyle(color: theme.colorScheme.onPrimary),
                    ),
                  ],
                ),
              ),
            ),

            _buildDrawerItem(theme, Icons.person, "Profile", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePageScreen()),
              );
            }),
            _buildDrawerItem(
              theme,
              Icons.verified_user,
              "Submit Verification",
              () {
                Navigator.pop(context);
                _showVerificationDialog(uid);
              },
            ),
            _buildDrawerItem(theme, Icons.upload_file, "Documents", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DocumentUploadScreen()),
              );
            }),
            _buildDrawerItem(theme, Icons.visibility, "View Status", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ViewStatusScreen(uid: uid)),
              );
            }),
            _buildDrawerItem(
              theme,
              Icons.notifications,
              unreadCount > 0
                  ? 'Notifications ($unreadCount)'
                  : 'Notifications',
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EmployeeNotificationsScreen(),
                  ),
                );
              },
            ),
            _buildDrawerItem(theme, Icons.help_outline, "Help & Support", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SupportHelpScreen()),
              );
            }),
            _buildDrawerItem(theme, Icons.settings, "Settings", () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EmployeeSettingsScreen(),
                ),
              );
            }),
            const Divider(),
            _buildDrawerItem(theme, Icons.logout, "Sign Out", () async {
              Navigator.pop(context);
              await handleSignOut(context);
            }),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 0,
        title: const Text(
          'Employee Dashboard',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                _formatTime(_currentTime),
                style: TextStyle(color: theme.colorScheme.onPrimary),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildDashboardButton(theme, "Profile", Icons.person, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfilePageScreen()),
              );
            }),
            _buildDashboardButton(
              theme,
              "Submit Verification",
              Icons.verified_user,
              () => _showVerificationDialog(uid),
            ),
            _buildDashboardButton(
              theme,
              "Document Upload",
              Icons.upload_file,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DocumentUploadScreen(),
                  ),
                );
              },
            ),
            _buildDashboardButton(theme, "View Status", Icons.visibility, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ViewStatusScreen(uid: uid)),
              );
            }),
            _buildDashboardButton(
              theme,
              "Notifications",
              Icons.notifications,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EmployeeNotificationsScreen(),
                  ),
                );
              },
            ),
            _buildDashboardButton(
              theme,
              "Support / Help",
              Icons.help_outline,
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SupportHelpScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardButton(
    ThemeData theme,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: theme.colorScheme.onPrimary),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onPrimary,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    ThemeData theme,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(
        title,
        style: TextStyle(fontSize: 16, color: theme.textTheme.bodyLarge?.color),
      ),
      onTap: onTap,
    );
  }
}
