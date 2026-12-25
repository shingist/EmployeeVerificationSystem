import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:employee_verification_system/utils/export_service.dart';

class DataBackupExportScreen extends StatefulWidget {
  const DataBackupExportScreen({super.key});

  @override
  State<DataBackupExportScreen> createState() =>
      _DataBackupExportScreenState();
}

class _DataBackupExportScreenState extends State<DataBackupExportScreen> {
  bool exporting = false;

  Future<void> _exportHistory() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => exporting = true);
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('verifications')
          .where('uid', isEqualTo: uid)
          .get();

      final rows = snapshot.docs.map((doc) {
        final data = doc.data();
        final submitted = data['submittedAt'] ?? data['submitted_at'];
        return <String, dynamic>{
          'reference': doc.id,
          'fullName': data['fullName'] ?? '',
          'idNumber': data['idNumber'] ?? '',
          'department': data['department'] ?? '',
          'position': data['position'] ?? '',
          'status': data['status'] ?? 'Pending',
          'submittedAt': submitted is Timestamp
              ? submitted.toDate().toIso8601String()
              : submitted?.toString() ?? '',
        };
      }).toList();

      const columns = <String>[
        'reference',
        'fullName',
        'idNumber',
        'department',
        'position',
        'status',
        'submittedAt',
      ];

      final content = mapListToCsv(rows, columns);
      final fileName =
          'verification-history-${DateTime.now().toIso8601String().split('T').first}.csv';
      final result = await exportText(
        fileName: fileName,
        content: content,
        mimeType: 'text/csv;charset=utf-8',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result == null
              ? 'Verification history exported.'
              : 'Verification history saved to $result'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $error')),
      );
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Backup & Export'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Export Options',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              icon: exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download),
              label: Text(exporting
                  ? 'Exporting...'
                  : 'Export Verification History'),
              onPressed: exporting ? null : _exportHistory,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'The export contains your submitted verification details and status history in CSV format.',
            ),
          ],
        ),
      ),
    );
  }
}
