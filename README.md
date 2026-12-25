# Employee Verification System

This repository contains the complete Employee Verification System implementation for National Treasury employee verification workflows.

## Applications

### ASP.NET Core web application

The web application is located at the repository root and is an ASP.NET Core MVC system for browser-based users.

It provides:

- Employee registration and verification submission
- HR document and employee verification review
- Administrator user, support, audit, analytics, notification, and report management
- Role-based employee, HR, and administrator dashboards
- Firebase Authentication and Cloud Firestore integration
- Local document upload storage with file-type and size validation
- Role protection and administrator password management

The web application is built with ASP.NET Core .NET 8.

Run it locally:

```powershell
dotnet restore
dotnet run
```

### Flutter mobile application

The mobile application is located in `employee_verification_system/`. It is a shared Flutter and Dart client for Android and iOS, with web support through the same codebase.

It provides:

- Employee, HR, and administrator authentication
- Verification submissions and status viewing
- Document upload workflows
- HR and administrator review functionality
- Notifications and support requests
- Profile and preference management
- CSV and JSON data exports

Run it locally:

```powershell
cd employee_verification_system
flutter pub get
flutter run
```

## Shared backend

Both applications use Firebase Authentication and Cloud Firestore collections, including:

- `users`
- `verifications`
- `uploaded_documents`
- `notifications`
- `support_requests`
- `hr_support_requests`
- `audit_logs`
- `system_settings`

## Security

- Keep Firebase private keys outside source control.
- Restrict Firebase and Firestore access with production security rules.
- Use separate environment-specific Firebase projects and credentials.
- Do not commit generated build output or runtime-uploaded documents.

## Mobile repository

The dedicated Flutter mobile repository is:

https://github.com/shingist/EmployeeVerificationSystem-Mobile
