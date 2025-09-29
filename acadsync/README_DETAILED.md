# AcadSync - Academic Management System

AcadSync is a comprehensive Flutter-based academic management system designed for educational institutions. It provides role-based access for students, teachers, and administrators to manage academic activities, schedules, files, notifications, and workflows efficiently.

## 🚀 Features

### Core Functionality
- **Multi-Role Authentication**: Support for Students, Teachers, and Administrators
- **Academic Management**: Departments, Sections, Subjects, and Timetables
- **Schedule Management**: Class schedules, timetable generation, and day order management
- **File Management**: Upload, download, share, and organize academic files
- **Workflow Management**: Substitution requests, on-duty requests, and leave management
- **Notification System**: Real-time notifications with push notification support
- **Profile Management**: User profiles with role-specific information
- **Settings & Preferences**: Theme management, notification settings, and app preferences

### Technical Features
- **Offline Support**: Local caching with Hive database
- **Real-time Updates**: WebSocket integration for live updates
- **Biometric Authentication**: Fingerprint and face recognition support
- **Multi-language Support**: English and Hindi localization
- **Responsive Design**: Adaptive UI for different screen sizes
- **Dark/Light Theme**: System-aware theme switching

## 📱 App Architecture

The app follows **Clean Architecture** principles with **Feature-First** organization:

```
lib/
├── core/                    # Core functionality shared across features
├── features/               # Feature-specific modules
└── main.dart              # App entry point
```

## 🏗️ Project Structure & File Analysis

### Core Module (`lib/core/`)

#### Constants
- **`app_constants.dart`**: 
  - App-wide constants (app name, version, description)
  - Storage keys for secure data persistence
  - User roles (student, teacher, admin)
  - Request status constants
  - UI constants (padding, radius, colors)
  - Animation durations and network timeouts
  - Error and success messages

- **`api_constants.dart`**: 
  - API endpoints for all features
  - Base URLs for development and production
  - WebSocket event names
  - Authentication headers and token configuration
  - Request limits and pagination settings

#### Data Models (`lib/core/models/`)
All models use JSON serialization with code generation:

- **`user_model.dart`**: 
  - `User` class with authentication details
  - `UserProfile` class with role-specific information
  - Support for students, teachers, and admin profiles

- **`auth_models.dart`**: Authentication-related models
- **`department_model.dart`**: Academic department structure
- **`section_model.dart`**: Class section details and student lists
- **`subject_model.dart`**: Subject information and metadata
- **`schedule_model.dart`**: Class schedule and timetable models
- **`file_model.dart`**: File metadata, sharing, and permissions
- **`notification_model.dart`**: Notification types and content
- **`request_model.dart`**: Leave, on-duty, and other request types
- **`substitution_model.dart`**: Teacher substitution management
- **`api_response_models.dart`**: 
  - Response wrapper classes for consistent API handling
  - `MapResponse`, `ListMapResponse`, `StatsResponse`
  - `BulkOperationResponse`, `UploadUrlResponse`
  - `NotificationSettingsResponse`, `DayOrderResponse`, `TimetableResponse`

#### Network & Services
- **`dio_client.dart`**: 
  - HTTP client configuration with interceptors
  - Authentication token management
  - Request/response logging
  - Error handling and retry logic

- **`storage_service.dart`**: 
  - Local storage management using Hive
  - Secure token storage
  - User preferences and settings

- **`cache_service.dart`**: 
  - Caching strategy for offline support
  - Data expiration and refresh logic

- **`notification_service.dart`**: 
  - Push notifications setup
  - Local notifications
  - Notification channels and permissions

#### UI & Navigation
- **`app_theme.dart`**: 
  - Material Design 3 theme configuration
  - Light and dark theme support
  - Custom color schemes and typography

- **`app_router.dart`**: 
  - Go Router configuration
  - Route definitions and navigation guards
  - Role-based route access

### Features Module (`lib/features/`)

#### Authentication (`features/auth/`)
**Purpose**: Handle user authentication and session management

**Data Layer**:
- `auth_api_service.dart`: 
  - Login, register, logout endpoints
  - Token refresh functionality
  - User profile retrieval
- `auth_repository.dart`: 
  - Authentication business logic
  - Token management
  - Biometric authentication integration

**Presentation Layer**:
- `login_screen.dart`: 
  - Email/password login interface
  - Biometric authentication option
  - Remember me functionality
  - Form validation and error handling
- `register_screen.dart`: User registration with role selection
- `splash_screen.dart`: App initialization and auto-login
- `auth_provider.dart`: Riverpod state management for authentication

**Widgets**:
- `custom_text_field.dart`: Reusable input field with validation
- `password_field.dart`: Password input with visibility toggle
- `loading_button.dart`: Button with loading states and animations

#### Dashboard (`features/dashboard/`)
**Purpose**: Role-based home screens with quick access to features

**Screens**:
- `admin_dashboard.dart`: 
  - Administrator overview with system statistics
  - Quick access to user management
  - System health monitoring
- `teacher_dashboard.dart`: 
  - Teacher-specific dashboard
  - Class schedules and substitution requests
  - Student management tools
- `student_dashboard.dart`: 
  - Student interface with personal schedule
  - Assignment and notification access
- `admin_dashboard_enhanced.dart`: Advanced admin features

**Widgets**:
- `dashboard_card.dart`: Information display cards
- `notification_badge.dart`: Notification count indicators
- `quick_action_button.dart`: Quick access action buttons
- `schedule_card.dart`: Schedule display components

#### Academic Management (`features/academic/`)
**Purpose**: Manage academic structure (departments, sections, subjects)

**Data Layer**:
- `academic_api_service.dart`: 
  - Department CRUD operations
  - Section management with student lists
  - Subject creation and assignment
  - Academic statistics and reporting
- `academic_repository.dart`: Business logic for academic data
- `academic_repository_cached.dart`: 
  - Cached version with offline support
  - Smart cache invalidation
  - Fallback to cached data when offline

**Presentation**:
- `academic_providers.dart`: State management for academic data

**Key Features**:
- Department hierarchy management
- Section-wise student organization
- Subject allocation and scheduling
- Academic year and semester management

#### Schedule Management (`features/schedule/`)
**Purpose**: Handle class schedules and timetable generation

**Data Layer**:
- `schedule_api_service.dart`: 
  - Schedule CRUD operations
  - Timetable generation and management
  - Day order configuration
  - Period configuration management
- `schedule_repository.dart`: Schedule business logic

**Presentation**:
- `schedule_providers.dart`: Schedule state management

**Key Features**:
- Automated timetable generation
- Conflict detection and resolution
- Day order management
- Period configuration
- Bulk schedule updates

#### File Management (`features/files/`)
**Purpose**: Handle file upload, download, and sharing

**Data Layer**:
- `file_api_service.dart`: 
  - File upload with progress tracking
  - Secure file download
  - File sharing and permissions
  - File categorization and search
  - Bulk file operations

**Key Features**:
- Secure file upload to cloud storage
- File sharing with permission control
- File categorization and tagging
- Search and filter functionality
- Download management with progress tracking

#### Notifications (`features/notifications/`)
**Purpose**: Manage in-app and push notifications

**Data Layer**:
- `notification_api_service.dart`: 
  - Notification CRUD operations
  - Bulk notification management
  - Notification settings
  - Device registration for push notifications

**Key Features**:
- Real-time notification delivery
- Notification history and management
- Bulk operations (mark all read, delete)
- Notification preferences
- Push notification device registration

#### Workflow Management (`features/workflow/`)
**Purpose**: Handle institutional workflows and requests

**Data Layer**:
- `workflow_api_service.dart`: 
  - Substitution request management
  - Leave application processing
  - On-duty request handling
  - Workflow statistics and reporting
- `workflow_repository.dart`: Workflow business logic

**Key Features**:
- Teacher substitution requests
- Leave application workflow
- On-duty request management
- Approval/rejection workflows
- Request status tracking
- Workflow analytics

#### User Interface (`features/profile/`, `features/settings/`)
**Profile Management**:
- `profile_screen.dart`: User profile viewing and editing

**Settings**:
- `settings_screen.dart`: 
  - App preferences
  - Theme selection
  - Notification settings
  - Account management

## 🔧 Code Generation Explained

### Why `dart run build_runner build --delete-conflicting-outputs`?

This command is essential for generating boilerplate code automatically in Flutter projects that use code generation.

#### **What it does:**

1. **JSON Serialization** (`json_serializable`):
   - Generates `fromJson()` and `toJson()` methods for data models
   - Creates type-safe JSON parsing code
   - Handles nested objects and collections automatically

2. **Retrofit API Clients** (`retrofit_generator`):
   - Creates HTTP client implementations from abstract API service classes
   - Generates request/response handling code
   - Implements proper error handling and type conversion

3. **Riverpod Providers** (`riverpod_generator`):
   - Generates provider code for state management
   - Creates dependency injection setup
   - Handles provider lifecycle management

4. **Hive Type Adapters** (`hive_generator`):
   - Creates serialization code for local database models
   - Generates efficient binary serialization

#### **Why it's needed:**

- **Reduces Boilerplate**: Eliminates thousands of lines of repetitive code
- **Type Safety**: Ensures compile-time checking of API calls and data serialization
- **Consistency**: Maintains consistent patterns across the entire codebase
- **Error Prevention**: Reduces human errors in repetitive serialization code
- **Performance**: Generated code is optimized for performance

#### **The `--delete-conflicting-outputs` flag:**
- Removes existing generated files before creating new ones
- Prevents conflicts when model structures change
- Ensures clean regeneration of all generated code
- Resolves issues with stale generated code

#### **Generated Files (`.g.dart`):**
- `user_model.g.dart`: JSON serialization for User and UserProfile
- `auth_api_service.g.dart`: HTTP client implementation for authentication
- `academic_api_service.g.dart`: HTTP client for academic management
- `schedule_api_service.g.dart`: HTTP client for schedule management
- And many more...

#### **When to run it:**
- After modifying any model with `@JsonSerializable()`
- After changing API service methods with `@RestApi()`
- After updating providers with `@riverpod`
- When setting up the project for the first time
- When switching branches with model changes

## 🛠️ Development Setup

### Prerequisites
- Flutter SDK (3.9.0+)
- Dart SDK (3.9.0+)
- Android Studio / VS Code with Flutter extensions
- Git

### Installation
1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd acadsync
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate code** (IMPORTANT):
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**:
   ```bash
   flutter run
   ```

### Code Generation Workflow
Whenever you modify:
- Data models with `@JsonSerializable()`
- API services with `@RestApi()`
- Providers with `@riverpod`

**Always run**:
```bash
dart run build_runner build --delete-conflicting-outputs
```

For continuous generation during development:
```bash
dart run build_runner watch
```

## 📦 Dependencies

### Core Dependencies
- **flutter_riverpod** (2.5.1): State management and dependency injection
- **go_router** (14.2.0): Declarative routing and navigation
- **dio** (5.4.3): HTTP client for API calls
- **retrofit** (4.1.0): Type-safe HTTP client generation
- **json_annotation** (4.9.0): JSON serialization annotations
- **hive_flutter** (1.1.0): Local database and caching
- **flutter_secure_storage** (9.2.2): Secure token storage

### UI & UX
- **material_color_utilities** (0.11.1): Material Design 3 colors
- **flutter_svg** (2.0.10): SVG image support
- **cached_network_image** (3.3.1): Image caching and optimization
- **shimmer** (3.0.0): Loading animations
- **pull_to_refresh** (2.0.0): Pull-to-refresh functionality

### Utilities
- **intl** (0.19.0): Internationalization and date formatting
- **timeago** (3.6.1): Relative time formatting
- **uuid** (4.4.0): Unique identifier generation
- **logger** (2.3.0): Logging and debugging
- **equatable** (2.0.5): Value equality for models

### Development Dependencies
- **build_runner** (2.4.9): Code generation runner
- **json_serializable** (6.8.0): JSON serialization generation
- **retrofit_generator** (8.1.0): HTTP client generation
- **riverpod_generator** (2.4.0): Provider generation
- **hive_generator** (2.0.1): Hive type adapter generation

## 🎯 User Roles & Permissions

### Student Role
- **Dashboard**: Personal schedule, assignments, notifications
- **Schedule**: View class timetable and day order
- **Files**: Access shared resources and course materials
- **Requests**: Submit leave applications and on-duty requests
- **Profile**: Update personal information and preferences
- **Notifications**: Receive academic updates and announcements

### Teacher Role
- **Dashboard**: Class overview, student management, pending requests
- **Schedule**: Manage class schedules and substitutions
- **Files**: Upload and share course materials
- **Workflow**: Handle substitution requests and student approvals
- **Academic**: View assigned sections and subjects
- **Reports**: Access class statistics and performance data

### Administrator Role
- **Dashboard**: System overview, user management, analytics
- **Academic Management**: Create/manage departments, sections, subjects
- **User Management**: Add/remove users, assign roles
- **Schedule Management**: Generate timetables, manage day orders
- **Workflow Oversight**: Monitor all requests and approvals
- **System Settings**: Configure app settings and preferences
- **Reports & Analytics**: Access comprehensive system reports

## 🔐 Security Features

- **JWT Authentication**: Secure token-based authentication with refresh tokens
- **Biometric Authentication**: Fingerprint and face recognition support
- **Secure Storage**: Encrypted local storage for sensitive data
- **Role-based Access Control**: Feature access based on user roles
- **API Security**: Request/response encryption and validation
- **Session Management**: Automatic token refresh and logout on expiry
- **Data Encryption**: Sensitive data encrypted at rest and in transit

## 🌐 API Integration

The app integrates with a RESTful backend API:

### Authentication Endpoints
- `POST /api/v1/auth/login`: User authentication
- `POST /api/v1/auth/register`: User registration
- `POST /api/v1/auth/refresh`: Token refresh
- `GET /api/v1/auth/me`: Get current user
- `POST /api/v1/auth/logout`: User logout

### Academic Management
- `GET /api/v1/departments`: List departments
- `POST /api/v1/departments`: Create department
- `GET /api/v1/sections`: List sections
- `GET /api/v1/subjects`: List subjects

### File Management
- `POST /api/v1/files/upload-url`: Get upload URL
- `GET /api/v1/files/download/{key}`: Download file
- `POST /api/v1/files`: Create file record

### Real-time Features
- **WebSocket URL**: `ws://localhost:8080/ws`
- **Events**: substitution_update, request_update, schedule_update, notification

## 🧪 Testing

The project includes comprehensive testing:

### Test Structure
- **Unit Tests**: Business logic and utility functions
- **Widget Tests**: UI component testing
- **Integration Tests**: End-to-end user flows

### Running Tests
```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run specific test file
flutter test test/features/auth/auth_test.dart
```

## 📱 Platform Support

- **Android**: Minimum SDK 21 (Android 5.0+)
- **iOS**: iOS 12.0+
- **Web**: Progressive Web App support (experimental)
- **Desktop**: Windows, macOS, Linux (experimental)

## 🚀 Build & Deployment

### Development Build
```bash
flutter run --debug
```

### Release Build
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

### Build Configuration
- **Android**: Minimum SDK 21, Target SDK 34
- **iOS**: Deployment target 12.0
- **Obfuscation**: Enabled for release builds
- **Tree Shaking**: Enabled to reduce app size

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. **Important**: Run code generation
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
5. Run tests (`flutter test`)
6. Commit your changes (`git commit -m 'Add amazing feature'`)
7. Push to the branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

### Code Style Guidelines
- Follow Dart/Flutter style guidelines
- Use meaningful variable and function names
- Add comments for complex business logic
- Ensure all models have proper JSON serialization
- Write tests for new features

## 🐛 Troubleshooting

### Common Issues

1. **Build Errors After Model Changes**:
   ```bash
   flutter clean
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```

2. **Missing Generated Files**:
   - Ensure models have `@JsonSerializable()` annotation
   - Check that `part 'filename.g.dart';` is included
   - Run build_runner command

3. **API Connection Issues**:
   - Check `api_constants.dart` for correct base URL
   - Verify backend server is running
   - Check network permissions in AndroidManifest.xml

4. **iOS Build Issues**:
   ```bash
   cd ios
   pod install
   cd ..
   flutter clean
   flutter run
   ```

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Check the troubleshooting section
- Review the comprehensive code documentation
- Contact the development team

---

**AcadSync** - Streamlining Academic Management with Modern Technology 🎓
