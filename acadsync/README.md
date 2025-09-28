# AcadSync - Academic Management System

A comprehensive Flutter mobile application for academic management in educational institutions.

## Features

- **Authentication System** - Secure login with Paseto v4 tokens
- **Role-Based Access** - Student, Teacher, and Admin dashboards
- **Schedule Management** - View and manage class schedules
- **Substitution System** - Handle teacher substitutions
- **Request Management** - Leave and on-duty requests
- **File Management** - Upload and share academic files
- **Real-time Updates** - WebSocket integration for live notifications
- **Dark/Light Theme** - Material Design 3 theming

## Tech Stack

- **Framework**: Flutter 3.9+
- **State Management**: Riverpod
- **Backend Integration**: Dio + Retrofit
- **Local Storage**: Hive + Secure Storage
- **Authentication**: Paseto v4 tokens
- **Real-time**: WebSocket
- **UI/UX**: Material Design 3

## Prerequisites

- Flutter SDK 3.9.0 or higher
- Dart SDK 3.9.0 or higher
- Android Studio / VS Code with Flutter extensions
- iOS Simulator / Android Emulator (for testing)

## Installation

1. **Clone the repository**
```bash
cd /Users/pratikab/Developer/ProjectAcadSync/zeus/acadsync
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code files**
```bash
dart run build_runner build --delete-conflicting-outputs
```

4. **Create asset directories** (if not exists)
```bash
mkdir -p assets/images assets/icons assets/animations
```

## Running the App

### Development Mode
```bash
flutter run
```

### With specific device
```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

### Build for release
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App constants and configurations
│   ├── models/          # Core data models
│   ├── network/         # API client and interceptors
│   ├── router/          # Navigation configuration
│   ├── services/        # Core services (storage, notifications)
│   └── theme/           # App theming
├── features/
│   ├── auth/           # Authentication feature
│   ├── dashboard/      # Role-based dashboards
│   ├── profile/        # User profile
│   └── settings/       # App settings
└── main.dart           # App entry point
```

## Configuration

### Backend API
Update the backend URL in `lib/core/constants/api_constants.dart`:
```dart
static const String baseUrlDev = 'http://localhost:8080';  // Development
static const String baseUrlProd = 'https://your-domain.com'; // Production
```

### Fonts (Optional)
To use custom Inter fonts:
1. Download Inter font family from [Google Fonts](https://fonts.google.com/specimen/Inter)
2. Place font files in `assets/fonts/`
3. Uncomment font configuration in `pubspec.yaml`

## Testing

Run tests:
```bash
flutter test
```

Run with coverage:
```bash
flutter test --coverage
```

## Troubleshooting

### Build Errors
```bash
# Clean build cache
flutter clean
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### iOS Issues
```bash
cd ios
pod install
cd ..
flutter run
```

### Android Issues
- Ensure minimum SDK version is 21 in `android/app/build.gradle`
- Check internet permissions in `android/app/src/main/AndroidManifest.xml`

## Backend Integration

The app expects a backend server running at `http://localhost:8080` with:
- Paseto v4 authentication
- RESTful API endpoints
- WebSocket support at `/ws`
- Google Cloud Storage for file management

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is proprietary and confidential.

## Support

For support, email support@acadsync.com or raise an issue in the repository.
