import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadCvResumeScreen extends StatelessWidget {
  const UploadCvResumeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'CV / Resume',
      firestoreField: 'cvResume',
      storageFolder: 'cv_resume',
      description:
          'Upload your latest CV or resume. Accepted formats: PDF, DOCX, JPG, PNG.',
    );
  }
}
