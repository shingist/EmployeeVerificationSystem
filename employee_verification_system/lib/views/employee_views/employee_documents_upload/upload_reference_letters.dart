import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadReferenceLettersScreen extends StatelessWidget {
  const UploadReferenceLettersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Reference Letters',
      firestoreField: 'referenceLetters',
      storageFolder: 'reference_letters',
      description:
          'Upload letters of recommendation from previous employers or supervisors.',
    );
  }
}
