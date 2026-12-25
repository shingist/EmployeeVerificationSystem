import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadCriminalClearanceScreen extends StatelessWidget {
  const UploadCriminalClearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Criminal Clearance Certificate',
      firestoreField: 'criminalClearance',
      storageFolder: 'criminal_clearance',
      description:
          'Upload your criminal clearance certificate issued by SAPS or relevant authority. Accepted formats: PDF, JPG, PNG.',
    );
  }
}
