import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadTaxNumberConfirmationScreen extends StatelessWidget {
  const UploadTaxNumberConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Tax Number Confirmation',
      firestoreField: 'taxNumberConfirmation',
      storageFolder: 'tax_number_confirmation',
      description: 'Upload your SARS registration or tax number confirmation.',
    );
  }
}
