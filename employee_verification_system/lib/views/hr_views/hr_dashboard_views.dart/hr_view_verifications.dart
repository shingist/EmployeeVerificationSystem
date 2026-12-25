import 'package:employee_verification_system/models/hr_models/verification_records_model.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/hr_verifications_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HRViewVerificationsScreen extends StatelessWidget {
  const HRViewVerificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<HRVerificationsViewModel>(context);
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('View All Verifications'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: StreamBuilder<List<VerificationRecord>>(
        stream: vm.verificationsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final records = snapshot.data!;
          if (records.isEmpty) {
            return Center(
              child: Text(
                'No verifications submitted yet.',
                style: TextStyle(color: textColor),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              Color statusColor =
                  {
                    'Approved': Colors.green,
                    'Rejected': Colors.red,
                    'Pending': Colors.orange,
                  }[record.status] ??
                  Colors.grey;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 3,
                color: theme.cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Name: ${record.fullName}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: textColor,
                        ),
                      ),
                      Text(
                        'UID: ${record.uid}',
                        style: TextStyle(color: textColor),
                      ),
                      Text(
                        'ID Number: ${record.idNumber}',
                        style: TextStyle(color: textColor),
                      ),
                      Text(
                        'Department: ${record.department}',
                        style: TextStyle(color: textColor),
                      ),
                      Text(
                        'Position: ${record.position}',
                        style: TextStyle(color: textColor),
                      ),
                      Text(
                        'Status: ${record.status}',
                        style: TextStyle(color: statusColor),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
