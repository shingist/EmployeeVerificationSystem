import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadProofOfResidenceScreen extends StatelessWidget {
  const UploadProofOfResidenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Proof of Residence',
      firestoreField: 'proofOfResidence',
      storageFolder: 'proof_of_residence',
      description:
          'Upload a utility bill, bank statement, or lease agreement showing your current address. Accepted formats: PDF, JPG, PNG.',
    );
  }
}
