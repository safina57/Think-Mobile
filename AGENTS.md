# AGENTS.md - Think Mobile Development Guide

This document provides essential information for AI coding agents working on the Think mobile application.

## Project Overview

- **Project Name:** Think (formerly "social_media_pro_max_mobile")
- **Type:** Flutter mobile application for sharing knowledge and articles
- **Language:** Dart 3.10.7
- **Flutter Version:** 3.38.8 (stable)
- **Architecture:** BLoC pattern with Repository pattern
- **State Management:** flutter_bloc + hydrated_bloc
- **Local Storage:** Hive
- **Platforms:** Android, iOS, Web, Linux, macOS, Windows

## Build, Lint, and Test Commands

### Development
```bash
# Run app in debug mode
flutter run

# Run on specific platform
flutter run -d chrome          # Web
flutter run -d android          # Android
flutter run -d ios              # iOS
flutter run --release           # Release mode

# Clean and get dependencies
flutter clean
flutter pub get
```

### Code Generation (Hive models)
```bash
# One-time generation
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode for continuous generation
flutter pub run build_runner watch
```

### Testing
```bash
# Run all tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Run with coverage
flutter test --coverage
```

### Analysis and Linting
```bash
# Run static analysis
flutter analyze

# Check for outdated packages
flutter pub outdated

# Upgrade dependencies
flutter pub upgrade
```

### Building
```bash
flutter build apk              # Android APK
flutter build appbundle        # Android App Bundle
flutter build ios              # iOS build
flutter build web              # Web build
```

## Code Style Guidelines

### File Naming
- Use `snake_case` for all file names
- Follow pattern: `{feature}_{type}.dart`
  - Screens: `{name}_screen.dart` (e.g., `login_screen.dart`)
  - BLoCs: `{feature}_bloc.dart`, `{feature}_event.dart`, `{feature}_state.dart`
  - Models: `{name}_model.dart`
  - Widgets: `{name}_widget.dart`
  - Repositories: `{name}_repo.dart`

### Class Naming
- Use `PascalCase` for class names
- BLoC classes: `{Feature}Bloc` (e.g., `LoginBloc`)
- State classes: `{Feature}{Action}State` (e.g., `LoginLoadingState`, `LoginSuccessState`)
- Event classes: `{Feature}{Action}Event` (e.g., `LoginSubmitEvent`)
- Screen classes: `{Feature}Screen` (e.g., `LoginScreen`)
- Model classes: `{Name}Model` (e.g., `AuthModel`, `AllArticlesModel`)

### Variable and Function Naming
- Use `camelCase` for variables and functions
- Use `_leadingUnderscore` for private members
- Constants: Use `SCREAMING_SNAKE_CASE` for API constants in `ApiConstant` class
- Static const fields: Use `camelCase` (e.g., `primaryColor`, `loginUrl`)
- Route constants: `static const {screen}Url` pattern (e.g., `loginUrl = '/login'`)

### Import Organization
```dart
// 1. Dart core imports
import 'dart:io';

// 2. Package imports (third-party)
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// 3. Project imports (absolute from lib/)
import 'package:think/bloc/login_bloc/login_bloc.dart';
import 'package:think/utils/AppColors.dart';

// 4. Relative imports (same directory)
import 'login_state.dart';
import '../../repository/auth_repo.dart';
```

### Type Safety
- Always specify types explicitly for function parameters and return values
- Use nullable types (`?`) appropriately
- Avoid using `dynamic` unless absolutely necessary
- Prefer `final` and `const` where possible

### BLoC Pattern Structure
```dart
// Each feature has 3 files:
// 1. {feature}_bloc.dart - Business logic
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  AuthRepo repo;
  LoginBloc({required this.repo}) : super(LoginInitialState()) {
    on<LoginSubmitEvent>(_onLoginSubmit);
  }
}

// 2. {feature}_event.dart - Events
abstract class LoginEvent extends Equatable {}
class LoginSubmitEvent extends LoginEvent {
  final AuthModel authModel;
  LoginSubmitEvent({required this.authModel});
  @override
  List<Object?> get props => [authModel];
}

// 3. {feature}_state.dart - States
abstract class LoginState extends Equatable {}
class LoginInitialState extends LoginState {
  @override
  List<Object?> get props => [];
}
```

### Error Handling
```dart
try {
  emit(LoadingState());
  // Perform operation
  emit(SuccessState(data: result));
} on SocketException {
  emit(NoInternetState());
} catch (e) {
  emit(ErrorState(msg: e.toString()));
}
```

### Repository Pattern
- Create abstract repository interfaces: `abstract class AuthRepo {}`
- Implement with concrete classes: `class AuthRepoImpl extends AuthRepo {}`
- Inject repositories into BLoCs via constructor

### Navigation
- Use named routes with static constants in screen classes
```dart
class LoginScreen extends StatelessWidget {
  static const loginUrl = '/login';
}
Navigator.pushNamed(context, LoginScreen.loginUrl);
```

### UI/UX Patterns
- Use singleton pattern for services: `CToast.instance`, `hiveStore`
- Toast messages: `CToast.instance.showError(context, "message")`
- Success messages: `CToast.instance.showSuccess(context, "message")`
- Loading indicators: `CToast.instance.showLodingLoader(context)`

### Hive Model Generation
- Annotate models with `@HiveType(typeId: X)`
- Annotate fields with `@HiveField(Y)`
- Include part directive: `part 'user_model.g.dart';`
- Run code generation after changes

### Comments and Documentation
- Add meaningful comments for complex logic
- Document public APIs with dartdoc comments
- Remove commented-out code before committing
- Avoid print statements in production code

## Project Structure

```
lib/
├── bloc/                  # BLoC state management
│   ├── {feature}_bloc/
│   │   ├── {feature}_bloc.dart
│   │   ├── {feature}_event.dart
│   │   └── {feature}_state.dart
├── config/               # Configuration (constants, Hive setup)
├── model/                # Data models
├── navigator/            # Navigation & routing
├── repository/           # Data repositories (abstract + impl)
├── services/             # API clients and services
├── ui/                   # UI screens
│   └── {feature}/
│       └── {feature}_screen.dart
├── utils/                # Utility functions (colors, responsive, etc.)
└── widget/               # Reusable widgets
```

## Key Dependencies

- `flutter_bloc: ^8.1.3` - State management
- `hydrated_bloc: ^9.1.2` - Persistent state
- `hive: ^2.2.3` - Local database
- `equatable: ^2.0.5` - Value equality
- `http: ^1.1.0` - HTTP client
- `rxdart: ^0.27.7` - Reactive programming

## Common Patterns

### Session Management
```dart
// Open session after login
await hiveStore.openSession(UserAccessData(...));

// Check if session exists
bool hasSession = await hiveStore.isSession();

// Logout
await hiveStore.logOut();
```

### API Calls
- API constants defined in `lib/config/constant.dart`
- Use `AuthClient.instance` singleton for HTTP calls
- Base URL: `http://10.0.2.2:3000/api` (Android emulator)

### Theme and Colors
- Colors defined in `AppColors` class (`lib/utils/AppColors.dart`)
- Fonts defined in `ThinkFontFamily` class
- Current theme mode: `ThemeMode.dark`

## Testing Guidelines

- Write widget tests for UI components
- Write unit tests for BLoCs and repositories
- Use `flutter_test` package
- Mock dependencies using repository pattern
- Aim for meaningful coverage, not just numbers

## Best Practices

1. **State Management:** Always use BLoC for business logic; avoid StatefulWidget for complex state
2. **Immutability:** Use `Equatable` for all BLoC events and states
3. **Single Responsibility:** Keep BLoCs focused on one feature
4. **Error States:** Always handle loading, success, error, and no-internet states
5. **Separation of Concerns:** UI should only dispatch events and react to states
6. **Repository Pattern:** Never call APIs directly from BLoCs
7. **Code Generation:** Run build_runner after modifying Hive models
8. **Analysis:** Run `flutter analyze` before committing
9. **Formatting:** Use Dart's default formatter (no custom formatting rules)
10. **Linting:** Follow `flutter_lints` package recommendations

## What to Avoid

- Avoid `dynamic` types without good reason
- Avoid hardcoding strings; use constants
- Avoid print statements; use proper logging
- Avoid commented-out code in commits
- Avoid mixing absolute and relative imports inconsistently
- Avoid StatefulWidget for complex business logic (use BLoC instead)
- Avoid direct API calls from UI (use repositories)
- Avoid breaking changes without updating generated files

## Notes for Agents

- This is a Flutter/Dart project, NOT React Native or JavaScript
- The project uses BLoC pattern extensively (9+ BLoCs in codebase)
- Code generation is required for Hive models after changes
- The app supports multiple platforms; test platform-specific code
- Navigation uses named routes with static constants
- Session management uses Hive for persistence
- All API endpoints are centralized in `ApiConstant` class
- The project follows Flutter's recommended lints (`flutter_lints: ^6.0.0`)
