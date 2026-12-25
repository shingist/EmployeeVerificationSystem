import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadDisabilityDeclarationScreen extends StatelessWidget {
  const UploadDisabilityDeclarationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Disability Declaration',
      firestoreField: 'disabilityDeclaration',
      storageFolder: 'disability_declaration',
      description:
          'Upload a declaration if you require accommodations for a disability.',
    );
  }
}
