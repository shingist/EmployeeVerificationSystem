import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RolePermissionScreen extends StatefulWidget {
  const RolePermissionScreen({super.key});

  @override
  State<RolePermissionScreen> createState() => _RolePermissionScreenState();
}

class _RolePermissionScreenState extends State<RolePermissionScreen> {
  bool adminCanManageHR = true;
  bool hrCanVerifyEmployees = true;
  bool employeeCanViewStatus = true;
  bool employeeCanEditProfile = false;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  Future<void> _loadPermissions() async {
    final snapshot = await FirebaseFirestore.instance.collection('system_settings').doc('permissions').get();
    final data = snapshot.data();
    if (data == null) return;
    setState(() {
      adminCanManageHR = data['adminCanManageHR'] as bool? ?? true;
      hrCanVerifyEmployees = data['hrCanVerifyEmployees'] as bool? ?? true;
      employeeCanViewStatus = data['employeeCanViewStatus'] as bool? ?? true;
      employeeCanEditProfile = data['employeeCanEditProfile'] as bool? ?? false;
    });
  }

  Future<void> _savePermissions() async {
    await FirebaseFirestore.instance.collection('system_settings').doc('permissions').set({
      'adminCanManageHR': adminCanManageHR,
      'hrCanVerifyEmployees': hrCanVerifyEmployees,
      'employeeCanViewStatus': employeeCanViewStatus,
      'employeeCanEditProfile': employeeCanEditProfile,
      'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Permissions updated successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Role & Permission Management'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Assign roles and define access levels for Admin, HR, and Employees.',
              style: TextStyle(fontSize: 16, color: textColor),
            ),
            const SizedBox(height: 20),

            Text(
              'Admin Permissions',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            SwitchListTile(
              title: Text(
                'Can manage HR accounts',
                style: TextStyle(color: textColor),
              ),
              value: adminCanManageHR,
              onChanged: (val) => setState(() => adminCanManageHR = val),
              activeColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 12),
            Text(
              'HR Permissions',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            SwitchListTile(
              title: Text(
                'Can verify employee submissions',
                style: TextStyle(color: textColor),
              ),
              value: hrCanVerifyEmployees,
              onChanged: (val) => setState(() => hrCanVerifyEmployees = val),
              activeColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 12),
            Text(
              'Employee Permissions',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            SwitchListTile(
              title: Text(
                'Can view verification status',
                style: TextStyle(color: textColor),
              ),
              value: employeeCanViewStatus,
              onChanged: (val) => setState(() => employeeCanViewStatus = val),
              activeColor: theme.colorScheme.primary,
            ),
            SwitchListTile(
              title: Text(
                'Can edit profile information',
                style: TextStyle(color: textColor),
              ),
              value: employeeCanEditProfile,
              onChanged: (val) => setState(() => employeeCanEditProfile = val),
              activeColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: _savePermissions,
                icon: const Icon(Icons.save),
                label: const Text('Save Permissions'),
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
