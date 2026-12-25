import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');

  LocaleProvider() {
    _loadLocale();
  }

  Locale get locale => _locale;

  Future<void> _loadLocale() async {
    final preferences = await SharedPreferences.getInstance();
    final code = preferences.getString('preferredLocale') ?? 'en';
    _locale = Locale(code);
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('preferredLocale', locale.languageCode);
    notifyListeners();
  }
}
