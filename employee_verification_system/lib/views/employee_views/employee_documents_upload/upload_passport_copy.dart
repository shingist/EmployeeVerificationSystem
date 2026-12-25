import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadPassportCopyScreen extends StatelessWidget {
  const UploadPassportCopyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Passport Copy',
      firestoreField: 'passportCopy',
      storageFolder: 'passport_copy',
      description:
          'Upload a scanned copy of your passport. Accepted formats: PDF, JPG, PNG.',
    );
  }
}
