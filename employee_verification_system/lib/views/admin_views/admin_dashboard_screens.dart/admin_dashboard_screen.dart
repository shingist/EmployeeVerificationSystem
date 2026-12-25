import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:employee_verification_system/views/admin_views/admin_dashboard_screens.dart/admin_notification_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_dashboard_screens.dart/admin_settings_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_dashboard_screens.dart/admin_view_verifications.dart';
import 'package:employee_verification_system/views/admin_views/admin_dashboard_screens.dart/audit_logs_screen.dart';
import 'package:employee_verification_system/views/admin_views/admin_dashboard_screens.dart/hr_support_requests.dart';
import 'package:employee_verification_system/views/admin_views/admin_dashboard_screens.dart/manage_users_screen.dart';

import 'package:employee_verification_system/views/admin_views/admin_dashboard_screens.dart/support_requests_screen.dart';
import 'package:employee_verification_system/views/login_screen.dart';
import 'package:employee_verification_system/views/widgets/profile_widgets/profile_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late TimeOfDay _currentTime;
  Timer? _timer;

  int unreadCount = 0;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController uidController = TextEditingController();
  final TextEditingController messageController = TextEditingController();
  bool isSending = false;

  int pendingCount = 0;
  int approvedCount = 0;
  int rejectedCount = 0;
  int notificationCount = 0;

  String adminEmail = '';
  String adminName = 'Admin';

  @override
  void initState() {
    super.initState();
    _currentTime = TimeOfDay.now();
    _startClock();
    fetchCounts();
    fetchUnreadCount();
    final user = FirebaseAuth.instance.currentUser;
    adminEmail = user?.email ?? '';
    adminName = adminEmail.isNotEmpty ? adminEmail.split('@')[0] : 'Admin';
  }

  void _startClock() {
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      setState(() {
        _currentTime = TimeOfDay.now();
      });
    });
  }

  Future<void> fetchUnreadCount() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await _firestore
        .collection('notifications')
        .doc(uid)
        .collection('notifications')
        .where('read', isEqualTo: false)
        .get();

    setState(() {
      unreadCount = snapshot.docs.length;
    });
  }

  Future<void> fetchCounts() async {
    final snapshot = await _firestore.collection('verifications').get();
    final docs = snapshot.docs.map((doc) => doc.data()).toList();

    setState(() {
      pendingCount = docs.where((d) => d['status'] == 'Pending').length;
      approvedCount = docs.where((d) => d['status'] == 'Approved').length;
      rejectedCount = docs.where((d) => d['status'] == 'Rejected').length;
    });

    final notifications = await _firestore.collection('notifications').get();
    setState(() {
      notificationCount = notifications.docs.length;
    });
  }

  Future<void> sendMessage() async {
    final uid = uidController.text.trim();
    final message = messageController.text.trim();

    if (uid.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both UID and message')),
      );
      return;
    }

    setState(() => isSending = true);

    try {
      await _firestore.collection('notifications').add({
        'uid': uid,
        'message': message,
        'sender': 'Admin',
        'timestamp': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message sent successfully')),
      );

      uidController.clear();
      messageController.clear();
      fetchCounts();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() => isSending = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(TimeOfDay time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      onDrawerChanged: (isOpened) {
        if (isOpened) fetchUnreadCount();
      },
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
                      "Welcome, $adminName",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                    Text(
                      adminEmail,
                      style: TextStyle(color: theme.colorScheme.onPrimary),
                    ),
                    const SizedBox(height: 12),

                    Text(
                      "Your role: Admin",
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
            _drawerItem(
              Icons.dashboard,
              'System Overview',
              () => Navigator.pop(context),
            ),

            _drawerItem(Icons.person, 'Manage Users', () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageUsersScreen()),
              );
            }),
            _drawerItem(Icons.history, 'Audit Logs', () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminAuditLogsScreen()),
              );
            }),
            _drawerItem(Icons.assignment, 'View Verifications', () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ViewVerificationsScreen(),
                ),
              );
            }),
            _drawerItem(
              Icons.notifications,
              unreadCount > 0
                  ? 'Notifications ($unreadCount)'
                  : 'Notifications',
              () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminNotificationScreen(),
                  ),
                ).then((_) => fetchUnreadCount());
              },
            ),
            _drawerItem(Icons.support_agent, 'Employee Support Requests', () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EmployeeSupportRequestsScreen(),
                ),
              );
            }),
            _drawerItem(Icons.support_agent, 'HR Support Requests', () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HRSupportRequestsScreen(),
                ),
              );
            }),
            _drawerItem(Icons.settings, 'Settings', () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminSettingsScreen()),
              );
            }),
            const Divider(),
            _drawerItem(Icons.logout, 'Sign Out', () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }),
          ],
        ),
      ),
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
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
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              'Verification Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatusCard(label: 'Pending', count: pendingCount),
                _StatusCard(label: 'Approved', count: approvedCount),
                _StatusCard(label: 'Rejected', count: rejectedCount),
                _StatusCard(
                  label: 'Notifications',
                  count: notificationCount,
                  isAlert: true,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Quick Links',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            _QuickLinkButton(
              label: 'Manage Users',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ManageUsersScreen()),
              ),
            ),
            _QuickLinkButton(
              label: 'View Verifications',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ViewVerificationsScreen()),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Audit & Logs',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            _QuickLinkButton(
              label: 'Audit Logs',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminAuditLogsScreen()),
              ),
            ),
            _QuickLinkButton(
              label: 'Employee Support Requests',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EmployeeSupportRequestsScreen(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Send Message',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: uidController,
              decoration: InputDecoration(
                labelText: 'Recipient UID (HR or Employee)',
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: messageController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Message',
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            isSending
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: sendMessage,
                    icon: const Icon(Icons.send),
                    label: const Text('Send Message'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  ListTile _drawerItem(IconData icon, String title, VoidCallback onTap) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(
        title,
        style: TextStyle(color: theme.textTheme.bodyLarge?.color),
      ),
      onTap: onTap,
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String label;
  final int count;
  final bool isAlert;

  const _StatusCard({
    required this.label,
    required this.count,
    this.isAlert = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isAlert ? theme.colorScheme.error : theme.colorScheme.primary;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 14, color: color),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLinkButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickLinkButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
          foregroundColor: theme.colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
