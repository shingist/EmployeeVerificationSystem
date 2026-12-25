import 'package:employee_verification_system/models/hr_models/employee_verification_model.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/verify_employee_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

class VerifyEmployeesScreen extends StatelessWidget {
  const VerifyEmployeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<VerifyEmployeesViewModel>(context);
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Employees'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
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
                  style: TextStyle(color: textColor),
                  onChanged: vm.updateSearch,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Checkbox(
                      value: vm.showVerified,
                      onChanged: (val) => vm.toggleShowVerified(val!),
                    ),
                    Text(
                      'Show Verified Employees',
                      style: TextStyle(color: textColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: StreamBuilder<List<EmployeeVerification>>(
              stream: vm.filteredEmployees,
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final employees = snapshot.data!;
                if (employees.isEmpty) {
                  return Center(
                    child: Text(
                      'No matching records found.',
                      style: TextStyle(color: textColor),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: employees.length,
                  itemBuilder: (context, index) {
                    final emp = employees[index];
                    Color statusColor =
                        {
                          'Approved': Colors.green,
                          'Rejected': Colors.red,
                          'Pending': Colors.orange,
                        }[emp.status] ??
                        Colors.grey;

                    return FutureBuilder<List<Map<String, dynamic>>>(
                      future: vm.fetchDocuments(emp.uid),
                      builder: (context, docSnap) {
                        final docs = docSnap.data ?? [];

                        return Card(
                          margin: const EdgeInsets.all(12),
                          elevation: 3,
                          color: theme.cardColor,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Name: ${emp.fullName}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: textColor,
                                  ),
                                ),
                                Text(
                                  'UID: ${emp.uid}',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  'ID Number: ${emp.idNumber}',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  'Department: ${emp.department}',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  'Position: ${emp.position}',
                                  style: TextStyle(color: textColor),
                                ),
                                Text(
                                  'Status: ${emp.status}',
                                  style: TextStyle(color: statusColor),
                                ),
                                const SizedBox(height: 12),
                                if (emp.status == 'Pending')
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () => vm.updateStatus(
                                          emp.uid,
                                          'Approved',
                                        ),
                                        icon: const Icon(Icons.check),
                                        label: const Text('Approve'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () => vm.updateStatus(
                                          emp.uid,
                                          'Rejected',
                                        ),
                                        icon: const Icon(Icons.close),
                                        label: const Text('Reject'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                      ElevatedButton.icon(
                                        onPressed: () => vm.sendNotification(
                                          emp.uid,
                                          '📄 Please upload your documents to complete verification. HR is awaiting your submission.',
                                        ),
                                        icon: const Icon(
                                          Icons.notifications_active,
                                        ),
                                        label: const Text('Request Docs'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              theme.colorScheme.primary,
                                          foregroundColor:
                                              theme.colorScheme.onPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 12),
                                Text(
                                  '📄 Submitted Documents:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                if (docs.isEmpty)
                                  Text(
                                    'No documents uploaded.',
                                    style: TextStyle(color: textColor),
                                  )
                                else
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: docs.map((doc) {
                                      final name = doc['fileName'] ?? 'Unnamed';
                                      final url = doc['fileUrl'] ?? '';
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
                                            style: TextStyle(
                                              color: theme.colorScheme.primary,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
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
}
