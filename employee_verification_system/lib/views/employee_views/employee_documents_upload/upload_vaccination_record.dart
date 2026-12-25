import 'package:employee_verification_system/views/employee_views/employee_documents_upload/generic_upload.dart';
import 'package:flutter/material.dart';

class UploadVaccinationRecordScreen extends StatelessWidget {
  const UploadVaccinationRecordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const GenericUploadScreen(
      title: 'Vaccination Record',
      firestoreField: 'vaccinationRecord',
      storageFolder: 'vaccination_record',
      description: 'Upload your vaccination record (e.g. COVID-19, TB).',
    );
  }
}
