import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadEmploymentHistoryScreen extends StatelessWidget {
  const UploadEmploymentHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Employment History',
      firestoreField: 'employmentHistory',
      storageFolder: 'employment_history',
      description:
          'Upload signed or stamped documents showing your employment history.',
    );
  }
}
