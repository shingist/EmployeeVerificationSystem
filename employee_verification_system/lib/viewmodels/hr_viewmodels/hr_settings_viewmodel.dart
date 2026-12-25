import 'package:flutter/material.dart';

class HrSettingsViewModel extends ChangeNotifier {
  bool notificationsEnabled = true;
  bool showRoles = true;
  bool autoLockEnabled = false;
  String exportFormat = 'PDF';
  String selectedLanguage = 'English';

  final List<String> exportOptions = ['PDF', 'CSV'];
  final List<String> languages = [
    'English',
    'Sesotho',
    'IsiXhosa',
    'IsiZulu',
    'Afrikaans',
  ];

  void toggleNotifications(bool value) {
    notificationsEnabled = value;
    notifyListeners();
  }

  void toggleShowRoles(bool value) {
    showRoles = value;
    notifyListeners();
  }

  void toggleAutoLock(bool value) {
    autoLockEnabled = value;
    notifyListeners();
  }

  void setExportFormat(String format) {
    exportFormat = format;
    notifyListeners();
  }

  void setLanguage(String language) {
    selectedLanguage = language;
    notifyListeners();
  }
}
