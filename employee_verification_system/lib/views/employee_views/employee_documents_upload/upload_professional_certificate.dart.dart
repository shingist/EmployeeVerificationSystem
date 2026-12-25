import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadProfessionalCertificatesScreen extends StatelessWidget {
  const UploadProfessionalCertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Professional Certificates',
      firestoreField: 'certificates',
      storageFolder: 'certificates',
      description:
          'Upload your academic or professional certificates. Accepted formats: PDF, JPG, PNG.',
    );
  }
}
