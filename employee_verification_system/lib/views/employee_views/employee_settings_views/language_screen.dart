import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:employee_verification_system/utils/local_provider.dart';

class LanguageLocalizationScreen extends StatefulWidget {
  const LanguageLocalizationScreen({super.key});

  @override
  State<LanguageLocalizationScreen> createState() =>
      _LanguageLocalizationScreenState();
}

class _LanguageLocalizationScreenState
    extends State<LanguageLocalizationScreen> {
  final languages = const {
    'English': 'en',
    'Sesotho': 'st',
    'IsiXhosa': 'xh',
    'IsiZulu': 'zu',
    'Afrikaans': 'af',
  };

  String selectedLanguage = 'English';

  @override
  void initState() {
    super.initState();
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final snapshot = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final preferred = snapshot.data()?['preferredLanguage']?.toString();
    if (preferred != null && languages.containsKey(preferred)) {
      setState(() => selectedLanguage = preferred);
    }
  }

  Future<void> _savePreference(String language) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection('users').doc(uid).set(
      {'preferredLanguage': language},
      SetOptions(merge: true),
    );

    final localeCode = languages[language]!;
    await context.read<LocaleProvider>().setLocale(Locale(localeCode));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$language selected')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Language & Localization'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: DropdownButtonFormField<String>(
          value: selectedLanguage,
          decoration: const InputDecoration(
            labelText: 'Select Language',
            border: OutlineInputBorder(),
          ),
          items: languages.keys
              .map((lang) => DropdownMenuItem(value: lang, child: Text(lang)))
              .toList(),
          onChanged: (language) {
            if (language == null) return;
            setState(() => selectedLanguage = language);
            _savePreference(language);
          },
        ),
      ),
    );
  }
}
