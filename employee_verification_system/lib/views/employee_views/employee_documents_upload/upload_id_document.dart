import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadIdDocumentScreen extends StatelessWidget {
  const UploadIdDocumentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'ID Document',
      firestoreField: 'idDocument',
      storageFolder: 'id_documents',
      description:
          'Please upload a valid copy of your South African ID document. Accepted formats: PDF, JPG, PNG.',
    );
  }
}
