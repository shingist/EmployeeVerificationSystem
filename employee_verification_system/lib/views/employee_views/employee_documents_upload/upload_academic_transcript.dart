import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadAcademicTranscriptScreen extends StatelessWidget {
  const UploadAcademicTranscriptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Academic Transcript',
      firestoreField: 'academicTranscript',
      storageFolder: 'academic_transcripts',
      description:
          'Upload your official academic transcript. Accepted formats: PDF, JPG, PNG.',
    );
  }
}
