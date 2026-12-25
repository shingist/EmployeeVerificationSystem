import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:employee_verification_system/views/hr_views/hr_dashboard_views.dart/hr_help_support_screen.dart';
import 'package:employee_verification_system/views/hr_views/hr_dashboard_views.dart/hr_notification_screen.dart';
import 'package:employee_verification_system/views/hr_views/hr_dashboard_views.dart/hr_view_verifications.dart';
import 'package:employee_verification_system/views/hr_views/hr_dashboard_views.dart/verify_employee_screen.dart';
import 'package:employee_verification_system/views/login_screen.dart';
import 'package:employee_verification_system/views/hr_views/hr_dashboard_views.dart/hr_settings_screen.dart';
import 'package:employee_verification_system/views/widgets/profile_widgets/profile_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HRDashboardScreen extends StatefulWidget {
  const HRDashboardScreen({super.key});

  @override
  State<HRDashboardScreen> createState() => _HRDashboardScreenState();
}

class _HRDashboardScreenState extends State<HRDashboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late TimeOfDay _currentTime;
  Timer? _timer;

  int unreadCount = 0;
  String searchQuery = '';
  String selectedDepartment = 'All';
  String selectedPosition = 'All';
  bool showVerified = false;

  String hrEmail = '';
  String hrName = 'HR';

  final List<String> departments = [
    'All',
    'Finance',
    'Legal',
    'ICT',
    'HR',
    'Procurement',
  ];
  final List<String> positions = [
    'All',
    'Analyst',
    'Auditor',
    'Manager',
    'Clerk',
    'Developer',
  ];

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    hrEmail = user?.email ?? '';
    hrName = hrEmail.isNotEmpty ? hrEmail.split('@')[0] : 'HR';

    _currentTime = TimeOfDay.now();
    _startClock();
    fetchUnreadCount();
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

  String _formatTime(TimeOfDay time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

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
                      "Welcome, $hrName",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                    Text(
                      hrEmail,
                      style: TextStyle(color: theme.colorScheme.onPrimary),
                    ),
                    const SizedBox(height: 12),
                    // Optional: Add more scrollable content here
                    Text(
                      "Your role: HR",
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
              'Dashboard',
              () => Navigator.pop(context),
            ),
            _drawerItem(
              Icons.verified,
              'Verify Employees',
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const VerifyEmployeesScreen(),
                ),
              ),
            ),
            _drawerItem(
              Icons.assignment,
              'View Verifications',
              () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HRViewVerificationsScreen(),
                ),
              ),
            ),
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
                    builder: (_) => const HRNotificationScreen(),
                  ),
                ).then((_) => fetchUnreadCount());
              },
            ),
            _drawerItem(
              Icons.download,
              'Export Data',
              () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Export feature coming soon')),
              ),
            ),
            _drawerItem(
              Icons.help_outline,
              'Support / Help',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HRHelpSupportScreen()),
              ),
            ),
            _drawerItem(
              Icons.settings,
              'Settings',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HrSettingsScreen()),
              ),
            ),
            const Divider(),
            _drawerItem(
              Icons.logout,
              'Sign Out',
              () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              ),
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        title: const Text('HR Dashboard'),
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: 'Search by ID Number',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: theme.cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) =>
                      setState(() => searchQuery = value.trim().toLowerCase()),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedDepartment,
                        items: departments
                            .map(
                              (d) => DropdownMenuItem(value: d, child: Text(d)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => selectedDepartment = val!),
                        decoration: InputDecoration(
                          labelText: 'Filter by Department',
                          filled: true,
                          fillColor: theme.cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedPosition,
                        items: positions
                            .map(
                              (p) => DropdownMenuItem(value: p, child: Text(p)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => selectedPosition = val!),
                        decoration: InputDecoration(
                          labelText: 'Filter by Position',
                          filled: true,
                          fillColor: theme.cardColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox(
                      value: showVerified,
                      onChanged: (val) => setState(() => showVerified = val!),
                    ),
                    const Text('Show Verified Employees'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('verifications')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());

                final filtered = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final idNumber =
                      data['idNumber']?.toString().toLowerCase() ?? '';
                  final email = data['email']?.toString().toLowerCase() ?? '';
                  final username = email.split('@').first;
                  final department =
                      data['department']?.toString().toLowerCase() ?? '';
                  final position =
                      data['position']?.toString().toLowerCase() ?? '';
                  final status = data['status'] ?? 'Unverified';

                  final matchesSearch =
                      idNumber.contains(searchQuery) ||
                      username.contains(searchQuery);
                  final matchesDept =
                      selectedDepartment == 'All' ||
                      department == selectedDepartment.toLowerCase();
                  final matchesPos =
                      selectedPosition == 'All' ||
                      position == selectedPosition.toLowerCase();
                  final matchesStatus = showVerified
                      ? status == 'Approved'
                      : true;

                  return matchesSearch &&
                      matchesDept &&
                      matchesPos &&
                      matchesStatus;
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('No matching records found.'),
                  );
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final data = filtered[index].data() as Map<String, dynamic>;
                    final fullName = data['fullName'] ?? 'Unknown';
                    final uid = data['uid'] ?? '';
                    final idNumber = data['idNumber'] ?? '';
                    final department = data['department'] ?? '';
                    final position = data['position'] ?? '';
                    final status = data['status'] ?? 'Unverified';

                    Color statusColor;
                    switch (status) {
                      case 'Approved':
                        statusColor = Colors.green;
                        break;
                      case 'Rejected':
                        statusColor = Colors.red;
                        break;
                      case 'Pending':
                        statusColor = Colors.orange;
                        break;
                      default:
                        statusColor = Colors.grey;
                    }

                    return Card(
                      margin: const EdgeInsets.all(12),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Name: $fullName',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text('UID: $uid'),
                            Text('ID Number: $idNumber'),
                            Text('Department: $department'),
                            Text('Position: $position'),
                            Text(
                              'Status: $status',
                              style: TextStyle(color: statusColor),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              '📄 Submitted Documents:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            FutureBuilder<QuerySnapshot>(
                              future: FirebaseFirestore.instance
                                  .collection('verifications')
                                  .doc(uid)
                                  .collection('documents')
                                  .get(),
                              builder: (context, docSnapshot) {
                                if (!docSnapshot.hasData) {
                                  return const Text('Loading documents...');
                                }

                                final documents = docSnapshot.data!.docs;
                                if (documents.isEmpty) {
                                  return const Text('No documents uploaded.');
                                }

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: documents.map((doc) {
                                    final docData =
                                        doc.data() as Map<String, dynamic>;
                                    final name =
                                        docData['fileName'] ?? 'Unnamed';
                                    final url = docData['fileUrl'] ?? '';
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: GestureDetector(
                                        onTap: () async {
                                          if (url.toString().isEmpty) return;
                                          await launchUrl(Uri.parse(url.toString()));
                                        },
                                        child: Text(
                                          '• $name',
                                          style: const TextStyle(
                                            color: Colors.blue,
                                            decoration:
                                                TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  ListTile _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      onTap: onTap,
    );
  }
}
