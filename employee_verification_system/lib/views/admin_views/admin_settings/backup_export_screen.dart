import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:employee_verification_system/utils/export_service.dart';

class BackupExportScreen extends StatefulWidget {
  const BackupExportScreen({super.key});

  @override
  State<BackupExportScreen> createState() => _BackupExportScreenState();
}

class _BackupExportScreenState extends State<BackupExportScreen> {
  bool _autoBackupEnabled = true;
  String _selectedFormat = 'CSV';
  DateTime? _scheduledDate;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final snapshot = await FirebaseFirestore.instance
        .collection('system_settings')
        .doc('backup')
        .get();
    final data = snapshot.data();
    if (data == null) return;

    setState(() {
      _autoBackupEnabled = data['autoBackupEnabled'] as bool? ?? true;
      _selectedFormat = data['format']?.toString() ?? 'CSV';
      final scheduled = data['scheduledDate'];
      if (scheduled is Timestamp) _scheduledDate = scheduled.toDate();
    });
  }

  Future<void> _saveSettings() async {
    await FirebaseFirestore.instance
        .collection('system_settings')
        .doc('backup')
        .set({
      'autoBackupEnabled': _autoBackupEnabled,
      'format': _selectedFormat,
      'scheduledDate': _scheduledDate == null
          ? null
          : Timestamp.fromDate(_scheduledDate!),
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup settings saved')),
    );
  }

  void _pickBackupDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _scheduledDate = picked);
    }
  }

  Future<void> _exportData() async {
    setState(() => _exporting = true);
    try {
      final snapshot = await FirebaseFirestore.instance.collection('verifications').get();
      final rows = snapshot.docs.map((doc) {
        final data = doc.data();
        final submitted = data['submittedAt'] ?? data['submitted_at'];
        return <String, dynamic>{
          'reference': doc.id,
          'uid': data['uid'] ?? '',
          'fullName': data['fullName'] ?? '',
          'idNumber': data['idNumber'] ?? data['saIdNumber'] ?? '',
          'department': data['department'] ?? '',
          'position': data['position'] ?? '',
          'status': data['status'] ?? '',
          'submittedAt': submitted is Timestamp
              ? submitted.toDate().toIso8601String()
              : submitted?.toString() ?? '',
        };
      }).toList();

      const columns = <String>[
        'reference', 'uid', 'fullName', 'idNumber', 'department',
        'position', 'status', 'submittedAt'
      ];

      final date = DateTime.now().toIso8601String().split('T').first;
      String content;
      String fileName;
      String mimeType;

      if (_selectedFormat == 'JSON') {
        content = const JsonEncoder.withIndent('  ').convert(rows);
        fileName = 'verification-backup-$date.json';
        mimeType = 'application/json';
      } else {
        content = mapListToCsv(rows, columns);
        fileName = 'verification-backup-$date.csv';
        mimeType = 'text/csv;charset=utf-8';
      }

      final result = await exportText(
        fileName: fileName,
        content: content,
        mimeType: mimeType,
      );

      await _saveSettings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result == null
            ? 'Data exported as $_selectedFormat'
            : 'Data saved to $result')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _backupNow() => _exportData();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Backup & Export'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Manage data retention, export formats, and backup schedules.',
              style: TextStyle(fontSize: 16, color: textColor),
            ),
            const SizedBox(height: 20),

            SwitchListTile(
              title: Text(
                'Enable Automatic Backups',
                style: TextStyle(color: textColor),
              ),
              value: _autoBackupEnabled,
              onChanged: (value) {
                setState(() => _autoBackupEnabled = value);
              },
              activeColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),

            Text(
              'Select Export Format',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _selectedFormat,
              items: ['CSV', 'JSON']
                  .map(
                    (format) => DropdownMenuItem(
                      value: format,
                      child: Text(format, style: TextStyle(color: textColor)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedFormat = value);
                }
              },
              dropdownColor: theme.cardColor,
              iconEnabledColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Text(
                    _scheduledDate == null
                        ? 'No backup date selected'
                        : 'Scheduled Backup: ${_scheduledDate!.toLocal().toString().split(' ')[0]}',
                    style: TextStyle(color: textColor),
                  ),
                ),
                TextButton(
                  onPressed: _pickBackupDate,
                  child: Text(
                    'Pick Date',
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _exporting ? null : _exportData,
                  icon: const Icon(Icons.file_download),
                  label: const Text('Export Data'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _exporting ? null : _backupNow,
                  icon: const Icon(Icons.backup),
                  label: const Text('Backup Now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save),
                label: const Text('Save Backup Settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
