# Employee Verification System - Mobile App

The Flutter mobile application is a cross-platform client for the National Treasury Employee Verification System. It supports Android, iOS, and web builds through one shared Dart codebase.

## What the app does

- Employee, HR, and administrator role selection and authentication
- Firebase email/password registration and login
- Role-verified dashboard navigation
- Employee verification detail submission
- Employee document upload and status tracking
- HR verification review and employee document review
- Administrator account, notification, support, and verification management
- Support requests and notification messages
- Profile management and password reset
- Persistent theme, language, notification, and localization preferences
- CSV and JSON verification-history exports

## Technology

- Flutter and Dart
- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Provider state management
- Android, iOS, and web platform implementations

## Project structure

- `lib/main.dart` - application startup and providers
- `lib/Services` - Firebase authentication and verification services
- `lib/viewmodels` - application state and registration/login logic
- `lib/views` - employee, HR, and administrator interfaces
- `lib/models` - Firestore data models
- `lib/utils` - theme, locale, and export helpers
- `android` - Android platform project
- `ios` - iOS platform project
- `web` - web platform project

## Firebase setup

The app requires Firebase project configuration for Authentication, Firestore, and Storage.

1. Create or open the Firebase project.
2. Enable Email/Password authentication.
3. Register the Android app and place `google-services.json` in `android/app`.
4. Register the iOS app and place `GoogleService-Info.plist` in `ios/Runner`.
5. Configure web Firebase options in `lib/main.dart` or use generated FlutterFire configuration.
6. Apply Firebase and Firestore security rules appropriate to employee, HR, and administrator roles.

Do not commit private service account keys or credentials.

## Run locally

```powershell
flutter pub get
flutter run
```

Run on a specific device:

```powershell
flutter devices
flutter run -d <device-id>
```

Build for web:

```powershell
flutter build web
```

Build for Android:

```powershell
flutter build apk
```

## Validation

The project supports Flutter static analysis:

```powershell
flutter analyze
flutter test
```

## Repository

The mobile app is maintained alongside the ASP.NET web application in the Employee Verification System project set.
