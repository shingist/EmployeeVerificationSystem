import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadTrainingCertificatesScreen extends StatelessWidget {
  const UploadTrainingCertificatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Training Certificates',
      firestoreField: 'trainingCertificates',
      storageFolder: 'training_certificates',
      description: 'Upload certificates from completed training programs.',
    );
  }
}
