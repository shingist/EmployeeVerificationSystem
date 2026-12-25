import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LanguageSettingsScreen extends StatefulWidget {
  const LanguageSettingsScreen({super.key});

  @override
  State<LanguageSettingsScreen> createState() => _LanguageSettingsScreenState();
}

class _LanguageSettingsScreenState extends State<LanguageSettingsScreen> {
  String _selectedLanguage = 'English';
  String _selectedDateFormat = 'DD/MM/YYYY';
  String _selectedRegion = 'South Africa';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final snapshot = await FirebaseFirestore.instance.collection('system_settings').doc('localization').get();
    final data = snapshot.data();
    if (data == null) return;
    setState(() {
      _selectedLanguage = data['language']?.toString() ?? 'English';
      _selectedDateFormat = data['dateFormat']?.toString() ?? 'DD/MM/YYYY';
      _selectedRegion = data['region']?.toString() ?? 'South Africa';
    });
  }

  Future<void> _saveSettings() async {
    await FirebaseFirestore.instance.collection('system_settings').doc('localization').set({
      'language': _selectedLanguage,
      'dateFormat': _selectedDateFormat,
      'region': _selectedRegion,
      'updatedBy': FirebaseAuth.instance.currentUser?.uid,
      'updatedAt': Timestamp.now(),
    }, SetOptions(merge: true));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Language & localization settings saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Language & Localization'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Set default language, date formats, and regional settings.',
              style: TextStyle(fontSize: 16, color: textColor),
            ),
            const SizedBox(height: 20),

            Text(
              'Select Language',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _selectedLanguage,
              items: ['English', 'Sesotho', 'IsiXhosa', 'IsiZulu', 'Afrikaans']
                  .map(
                    (lang) => DropdownMenuItem(
                      value: lang,
                      child: Text(lang, style: TextStyle(color: textColor)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedLanguage = value);
                }
              },
              dropdownColor: theme.cardColor,
              iconEnabledColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),
            Text(
              'Select Date Format',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _selectedDateFormat,
              items: ['DD/MM/YYYY', 'MM/DD/YYYY', 'YYYY-MM-DD']
                  .map(
                    (format) => DropdownMenuItem(
                      value: format,
                      child: Text(format, style: TextStyle(color: textColor)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedDateFormat = value);
                }
              },
              dropdownColor: theme.cardColor,
              iconEnabledColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 20),
            Text(
              'Select Region',
              style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _selectedRegion,
              items:
                  [
                        'South Africa',
                        'United States',
                        'United Kingdom',
                        'India',
                        'Germany',
                      ]
                      .map(
                        (region) => DropdownMenuItem(
                          value: region,
                          child: Text(
                            region,
                            style: TextStyle(color: textColor),
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedRegion = value);
                }
              },
              dropdownColor: theme.cardColor,
              iconEnabledColor: theme.colorScheme.primary,
            ),

            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save),
                label: const Text('Save Settings'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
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
            ),
          ],
        ),
      ),
    );
  }
}
