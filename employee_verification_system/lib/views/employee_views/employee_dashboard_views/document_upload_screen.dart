import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_academic_transcript.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_bank_confirmation.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_contact_info.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_criminal_clearance.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_cv.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_disablilit_clearance.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_employment_history.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_medical_clearance.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_passport_copy.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_professional_certificate.dart.dart';

import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_id_document.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_proof_of_residence.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_reference_letters.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_tax_confirmation.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_training_certificate_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_documents_upload/upload_vaccination_record.dart';
import 'package:flutter/material.dart';

class DocumentUploadScreen extends StatelessWidget {
  const DocumentUploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        title: const Text('Documents'),
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Document Upload',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 16),

          _sectionHeader(theme, '🧑‍💼 Identity & Personal Verification'),
          _uploadTile(
            context,
            theme,
            'ID Document',
            Icons.badge,
            UploadIdDocumentScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Proof of Residence',
            Icons.home,
            UploadProofOfResidenceScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Passport Copy',
            Icons.travel_explore,
            UploadPassportCopyScreen(),
          ),

          _sectionHeader(theme, '🎓 Education & Qualifications'),
          _uploadTile(
            context,
            theme,
            'Academic Transcripts',
            Icons.school,
            UploadAcademicTranscriptScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Professional Certifications',
            Icons.workspace_premium,
            UploadProfessionalCertificatesScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Training Certificates',
            Icons.assignment_turned_in,
            UploadTrainingCertificatesScreen(),
          ),

          _sectionHeader(theme, '💼 Employment & Experience'),
          _uploadTile(
            context,
            theme,
            'CV / Resume',
            Icons.description,
            UploadCvResumeScreen(),
          ),

          _uploadTile(
            context,
            theme,
            'Reference Letters',
            Icons.mail_outline,
            UploadReferenceLettersScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Employment History',
            Icons.history,
            UploadEmploymentHistoryScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Contract / Offer Letter',
            Icons.assignment,
            UploadContactInfoScreen(),
          ),

          _sectionHeader(theme, '🏦 Financial & Legal'),
          _uploadTile(
            context,
            theme,
            'Bank Confirmation Letter',
            Icons.account_balance,
            UploadBankConfirmationScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Tax Number Confirmation',
            Icons.receipt_long,
            UploadTaxNumberConfirmationScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Criminal Clearance Certificate',
            Icons.security,
            UploadCriminalClearanceScreen(),
          ),

          _sectionHeader(theme, '🩺 Health & Compliance'),
          _uploadTile(
            context,
            theme,
            'Medical Clearance Certificate',
            Icons.health_and_safety,
            UploadMedicalClearanceScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Vaccination Record',
            Icons.vaccines,
            UploadVaccinationRecordScreen(),
          ),
          _uploadTile(
            context,
            theme,
            'Disability Declaration',
            Icons.accessibility_new,
            UploadDisabilityDeclarationScreen(),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.secondary,
        ),
      ),
    );
  }

  Widget _uploadTile(
    BuildContext context,
    ThemeData theme,
    String title,
    IconData icon,
    Widget? screen,
  ) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: screen != null
            ? () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => screen),
              )
            : () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$title screen not yet implemented')),
                );
              },
      ),
    );
  }
}
