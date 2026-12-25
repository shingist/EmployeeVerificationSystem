import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadContactInfoScreen extends StatelessWidget {
  const UploadContactInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Contact Info',
      firestoreField: 'contactInfo',
      storageFolder: 'contact_info',
      description:
          'Upload your contact details document. Accepted formats: PDF, JPG, PNG.',
    );
  }
}
