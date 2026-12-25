import 'package:employee_verification_system/utils/theme_controller.dart';
import 'package:employee_verification_system/utils/local_provider.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/hr_dashboard_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/hr_notification_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/hr_settings_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/hr_verifications_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/verify_employee_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/login_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/profile_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/admin_viewmodels/register_admin_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/employee_viewmodels/register_employee_viemodel.dart';
import 'package:employee_verification_system/viewmodels/hr_viewmodels/register_hr_viewmodel.dart';
import 'package:employee_verification_system/viewmodels/role_selection_viewmodel.dart';
import 'package:employee_verification_system/views/welcome_screen.dart';
import 'package:employee_verification_system/utils/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBJyXnWiGjDXEKdGxqeK6kil-nyns9iNzk",
        authDomain: "employeeverificationsyst-7e56a.firebaseapp.com",
        projectId: "employeeverificationsyst-7e56a",
        storageBucket: "employeeverificationsyst-7e56a.firebasestorage.app",
        messagingSenderId: "413480518249",
        appId: "1:413480518249:web:4bdcadabe73f4448a618f8",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => RoleSelectionViewModel()),
        ChangeNotifierProvider(create: (_) => RegisterHRViewModel()),
        ChangeNotifierProvider(create: (_) => RegisterEmployeeViewModel()),
        ChangeNotifierProvider(create: (_) => RegisterAdminViewModel()),
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => VerifyEmployeesViewModel()),
        ChangeNotifierProvider(create: (_) => HRVerificationsViewModel()),
        ChangeNotifierProvider(create: (_) => HrSettingsViewModel()),
        ChangeNotifierProvider(create: (_) => HRNotificationViewModel()),
        ChangeNotifierProvider(create: (_) => HRDashboardViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: Consumer2<ThemeProvider, LocaleProvider>(
        builder: (context, themeProvider, localeProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Employee Verification System',
            theme: themeProvider.themeData,
            darkTheme: ThemeData.dark(),
            themeMode: ThemeController.themeMode.value,
            locale: localeProvider.locale,
            supportedLocales: const [
              Locale('en'),
              Locale('st'),
              Locale('xh'),
              Locale('zu'),
              Locale('af'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: WelcomeScreen(),
          );
        },
      ),
    );
  }
}
