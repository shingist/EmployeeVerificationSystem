import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeData _themeData = ThemeData(primarySwatch: Colors.indigo);

  ThemeProvider() {
    _loadTheme();
  }

  ThemeData get themeData => _themeData;

  Future<void> _loadTheme() async {
    final preferences = await SharedPreferences.getInstance();
    final primaryValue = preferences.getInt('primaryThemeColor');
    if (primaryValue != null) {
      updateTheme(Color(primaryValue), Colors.amber);
    }
  }

  Future<void> updateTheme(Color primaryColor, Color accentColor) async {
    _themeData = ThemeData(
      primaryColor: primaryColor,
      colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
      appBarTheme: AppBarTheme(backgroundColor: primaryColor),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt('primaryThemeColor', primaryColor.toARGB32());
    notifyListeners();
  }
}
