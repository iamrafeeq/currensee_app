# AGENTS.md

## Project Overview
This project, `currensee_new`, is a Flutter-based application. It serves as a starting point for building cross-platform mobile, web, and desktop applications. The project includes platform-specific configurations for Android, iOS, Linux, macOS, Windows, and web.

## Architecture
The project follows the standard Flutter architecture with the following key components:

- **lib/**: Contains the main application logic, including `main.dart` as the entry point.
- **test/**: Includes test files for unit and widget testing.
- **platform-specific folders**: Each platform (e.g., `android/`, `ios/`, `linux/`) contains configuration and build files specific to that platform.
- **pubspec.yaml**: Defines project dependencies and metadata.

### Data Flow
The application uses Flutter's widget tree for UI rendering and state management. The `main.dart` file initializes the app and sets up the widget hierarchy.

## Developer Workflows

### Building the Project
- **Flutter Build**: Use `flutter build <platform>` to build the project for a specific platform (e.g., `flutter build apk` for Android).

### Running the Project
- **Flutter Run**: Use `flutter run` to run the project on a connected device or emulator.

### Testing
- **Widget Tests**: Run `flutter test` to execute tests in the `test/` directory. For example, `widget_test.dart` includes a basic counter increment test.

### Debugging
- Use `flutter run --debug` for debugging with hot reload.
- Use `flutter analyze` to check for code issues.

## Conventions and Patterns
- **State Management**: Follow Flutter's recommended practices for state management.
- **Testing**: Write widget tests using the `flutter_test` package, as demonstrated in `test/widget_test.dart`.
- **Material Design**: Use `uses-material-design: true` in `pubspec.yaml` to include Material Icons.

## Dependencies and Integration Points
- **Dependencies**: Defined in `pubspec.yaml`. Key dependencies include:
  - `flutter`: The Flutter SDK.
  - `cupertino_icons`: For iOS-style icons.
  - `flutter_test`: For testing.
- **Integration Points**:
  - Platform-specific configurations in `android/`, `ios/`, etc.
  - Assets and fonts can be added in the `flutter` section of `pubspec.yaml`.

## Key Files and Directories
- `lib/main.dart`: Entry point of the application.
- `test/widget_test.dart`: Example widget test.
- `pubspec.yaml`: Project dependencies and metadata.
- Platform-specific folders (e.g., `android/`, `ios/`): Configuration files for each platform.

## Notes for AI Agents
- Follow the Flutter documentation for general guidance: [Flutter Docs](https://docs.flutter.dev/).
- Ensure all dependencies are up-to-date by running `flutter pub get`.
- Use `flutter doctor` to verify the development environment setup.
