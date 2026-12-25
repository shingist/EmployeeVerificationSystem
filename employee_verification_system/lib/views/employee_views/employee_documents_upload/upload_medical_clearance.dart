import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadMedicalClearanceScreen extends StatelessWidget {
  const UploadMedicalClearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Medical Clearance Certificate',
      firestoreField: 'medicalClearance',
      storageFolder: 'medical_clearance',
      description:
          'Upload a medical clearance certificate if required for your role.',
    );
  }
}
