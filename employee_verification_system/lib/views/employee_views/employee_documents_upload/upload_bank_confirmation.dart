import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadBankConfirmationScreen extends StatelessWidget {
  const UploadBankConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Bank Confirmation Letter',
      firestoreField: 'bankConfirmation',
      storageFolder: 'bank_confirmation',
      description: 'Upload a bank confirmation letter for payroll setup.',
    );
  }
}
