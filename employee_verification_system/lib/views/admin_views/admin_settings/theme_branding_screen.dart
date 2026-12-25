import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:employee_verification_system/utils/theme_provider.dart';

class ThemeBrandingScreen extends StatefulWidget {
  const ThemeBrandingScreen({super.key});

  @override
  State<ThemeBrandingScreen> createState() => _ThemeBrandingScreenState();
}

class _ThemeBrandingScreenState extends State<ThemeBrandingScreen> {
  Color _primaryColor = Colors.indigo;
  Color _accentColor = Colors.amber;
  File? _logoImage;
  final TextEditingController _systemNameController = TextEditingController(
    text: 'Employee Verification System',
  );

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadBranding();
  }

  Future<void> _loadBranding() async {
    final snapshot = await FirebaseFirestore.instance.collection('system_settings').doc('branding').get();
    final data = snapshot.data();
    if (data == null) return;

    setState(() {
      _systemNameController.text = data['systemName']?.toString() ?? 'Employee Verification System';
      final primaryValue = data['primaryColor'] as int?;
      final accentValue = data['accentColor'] as int?;
      if (primaryValue != null) _primaryColor = Color(primaryValue);
      if (accentValue != null) _accentColor = Color(accentValue);
    });
    await Provider.of<ThemeProvider>(context, listen: false)
        .updateTheme(_primaryColor, _accentColor);
  }

  Future<void> _pickLogo() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _logoImage = File(pickedFile.path));
    }
  }

  Future<void> _saveBranding() async {
    await Provider.of<ThemeProvider>(
      context,
      listen: false,
    ).updateTheme(_primaryColor, _accentColor);

    await FirebaseFirestore.instance.collection('system_settings').doc('branding').set({
      'systemName': _systemNameController.text.trim(),
      'primaryColor': _primaryColor.toARGB32(),
      'accentColor': _accentColor.toARGB32(),
      'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Branding settings applied system-wide')),
    );
  }

  Future<void> _resetToDefault() async {
    setState(() {
      _primaryColor = Colors.indigo;
      _accentColor = Colors.amber;
      _systemNameController.text = 'Employee Verification System';
    });

    await Provider.of<ThemeProvider>(
      context,
      listen: false,
    ).updateTheme(_primaryColor, _accentColor);

    await FirebaseFirestore.instance.collection('system_settings').doc('branding').set({
      'systemName': 'Employee Verification System',
      'primaryColor': _primaryColor.toARGB32(),
      'accentColor': _accentColor.toARGB32(),
      'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Theme reset to default')),
    );
  }

  @override
  void dispose() {
    _systemNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme & Branding'),
        backgroundColor: themeProvider.themeData.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Customize system colors, logos, and identity.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),

            const Text('System Name / Tagline'),
            TextField(
              controller: _systemNameController,
              decoration: InputDecoration(
                hintText: 'Enter system name',
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text('Upload Logo'),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _pickLogo,
              child: _logoImage != null
                  ? Image.file(_logoImage!, height: 100)
                  : Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: const Center(child: Text('Tap to upload logo')),
                    ),
            ),

            const SizedBox(height: 20),

            const Text('Primary Color'),
            DropdownButton<Color>(
              value: _primaryColor,
              items:
                  [
                        Colors.indigo,
                        Colors.blue,
                        Colors.green,
                        Colors.red,
                        Colors.orange,
                      ]
                      .map(
                        (color) => DropdownMenuItem(
                          value: color,
                          child: Container(
                            width: 100,
                            height: 20,
                            color: color,
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _primaryColor = value);
                }
              },
            ),

            const SizedBox(height: 20),

            const Text('Accent Color'),
            DropdownButton<Color>(
              value: _accentColor,
              items:
                  [
                        Colors.amber,
                        Colors.pink,
                        Colors.teal,
                        Colors.deepPurple,
                        Colors.cyan,
                      ]
                      .map(
                        (color) => DropdownMenuItem(
                          value: color,
                          child: Container(
                            width: 100,
                            height: 20,
                            color: color,
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _accentColor = value);
                }
              },
            ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _saveBranding,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Branding'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _resetToDefault,
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset to Default'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: const BorderSide(color: Colors.black),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 14,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
