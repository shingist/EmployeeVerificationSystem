import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/view_status_screen.dart';
import 'package:employee_verification_system/views/employee_views/employee_dashboard_views/employee_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DetailsSubmissionScreen extends StatefulWidget {
  final String uid;
  final bool fromStatusScreen;

  const DetailsSubmissionScreen({
    super.key,
    required this.uid,
    this.fromStatusScreen = false,
  });

  @override
  State<DetailsSubmissionScreen> createState() =>
      _DetailsSubmissionScreenState();
}

class _DetailsSubmissionScreenState extends State<DetailsSubmissionScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController idController = TextEditingController();

  final List<String> countries = [
    'South Africa',
    'Lesotho',
    'Botswana',
    'Namibia',
    'Zimbabwe',
    'Mozambique',
    'Zambia',
    'Malawi',
    'Nigeria',
    'Kenya',
    'Ghana',
    'Uganda',
    'Tanzania',
    'Rwanda',
    'Burundi',
    'Ethiopia',
    'Egypt',
    'Morocco',
    'Algeria',
    'Tunisia',
    'India',
    'China',
    'United States',
    'United Kingdom',
    'Germany',
    'France',
    'Brazil',
    'Australia',
    'Canada',
    'New Zealand',
  ];
  String? selectedCountry;

  String? selectedDepartment;
  String? selectedPosition;
  bool isSubmitting = false;

  final List<String> departments = [
    'Budget Office',
    'Public Finance',
    'Economic Policy',
    'Asset and Liability Management',
    'Financial Accounting',
    'Supply Chain Management',
    'Intergovernmental Relations',
    'Tax Policy',
    'International Economic Policy',
    'Corporate Services',
    'Internal Audit',
    'Information Technology',
    'Human Resources',
    'Legal Services',
  ];

  final List<String> positions = [
    'Director',
    'Deputy Director',
    'Chief Financial Officer',
    'Financial Analyst',
    'Budget Analyst',
    'Supply Chain Officer',
    'Internal Auditor',
    'IT Systems Administrator',
    'HR Practitioner',
    'Legal Advisor',
    'Economist',
    'Tax Specialist',
    'Administrative Officer',
    'Senior Clerk',
    'Data Analyst',
    'Developer',
  ];

  Future<void> submitDetails() async {
    final uid = _auth.currentUser?.uid;

    if (uid == null || uid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: UID is missing. Please log in again.'),
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() => isSubmitting = true);

      try {
        await _firestore.collection('verifications').doc(uid).set({
          'uid': uid,
          'fullName': fullNameController.text.trim(),
          'country': countryController.text.trim(),
          'idNumber': idController.text.trim(),
          'department': selectedDepartment,
          'position': selectedPosition,
          'submittedAt': Timestamp.now(),
          'submitted_at': Timestamp.now(),
          'status': 'Pending',
          'email': _auth.currentUser?.email ?? '',
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verification submitted. Awaiting review.'),
          ),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ViewStatusScreen(uid: uid)),
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      } finally {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final uid = widget.uid;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.colorScheme.primary,
        title: const Text('Submit Verification Details'),
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => widget.fromStatusScreen
                    ? ViewStatusScreen(uid: uid)
                    : const EmployeeDashboardScreen(),
              ),
            );
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Please provide your employment details to verify your role at the National Treasury.',
                style: TextStyle(fontSize: 16, color: textColor),
              ),
              const SizedBox(height: 24),
              _buildTextField(
                label: 'Full Name and Surname',
                controller: fullNameController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Full name is required';
                  }
                  if (value.trim().length < 3) {
                    return 'Must be at least 3 characters';
                  }
                  if (!RegExp(r'^[A-Za-z\s\-]+$').hasMatch(value.trim())) {
                    return 'Only letters allowed';
                  }
                  return null;
                },
              ),
              _buildDropdown(
                label: 'Country of Origin',
                value: selectedCountry,
                items: countries,
                onChanged: (val) => setState(() => selectedCountry = val),
                validator: (val) => val == null ? 'Select your country' : null,
              ),

              _buildTextField(
                label: 'South African ID Number',
                controller: idController,
                keyboardType: TextInputType.number,
                maxLength: 13,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'ID number is required';
                  }
                  if (value.length != 13) {
                    return 'Must be exactly 13 digits';
                  }
                  if (!RegExp(r'^\d{13}$').hasMatch(value)) {
                    return 'Only digits allowed';
                  }
                  return null;
                },
              ),
              _buildDropdown(
                label: 'Department',
                value: selectedDepartment,
                items: departments,
                onChanged: (val) => setState(() => selectedDepartment = val),
                validator: (val) => val == null ? 'Select a department' : null,
              ),
              _buildDropdown(
                label: 'Position',
                value: selectedPosition,
                items: positions,
                onChanged: (val) => setState(() => selectedPosition = val),
                validator: (val) => val == null ? 'Select a position' : null,
              ),
              const SizedBox(height: 24),
              isSubmitting
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: submitDetails,
                      icon: const Icon(Icons.send),
                      label: const Text('Submit Verification'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
  }) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        validator: validator,
        style: TextStyle(color: textColor),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: theme.cardColor,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    required String? Function(String?) validator,
  }) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items
            .map(
              (item) => DropdownMenuItem(
                value: item,
                child: Text(item, style: TextStyle(color: textColor)),
              ),
            )
            .toList(),
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: theme.cardColor,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        style: TextStyle(color: textColor),
        dropdownColor: theme.cardColor,
        iconEnabledColor: theme.colorScheme.primary,
      ),
    );
  }
}
