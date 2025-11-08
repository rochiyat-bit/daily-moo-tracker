# Setup Instructions

## Prerequisites

Before you begin, ensure you have the following installed:

1. **Flutter SDK** (version >=3.0.0)
   - Download from: https://flutter.dev/docs/get-started/install
   - Add Flutter to your PATH

2. **Dart SDK** (included with Flutter)

3. **IDE** (choose one):
   - Android Studio with Flutter plugin
   - VS Code with Flutter extension
   - IntelliJ IDEA with Flutter plugin

4. **Platform-specific tools**:
   - **For Android**: Android Studio, Android SDK
   - **For iOS**: Xcode (macOS only)

## Installation Steps

### 1. Verify Flutter Installation

```bash
flutter doctor
```

Make sure all checkmarks are green. Fix any issues before proceeding.

### 2. Clone the Repository

```bash
git clone https://github.com/rochiyat-bit/daily-moo-tracker.git
cd daily-moo-tracker
```

### 3. Install Dependencies

```bash
flutter pub get
```

This will download all the required packages defined in `pubspec.yaml`.

### 4. Verify Installation

```bash
flutter pub deps
```

This shows all dependencies and their versions.

## Running the App

### On Android Emulator/Device

1. Start an Android emulator or connect a physical device
2. Run:
```bash
flutter run
```

### On iOS Simulator/Device (macOS only)

1. Start iOS simulator or connect a physical device
2. Run:
```bash
flutter run
```

### In Chrome (Web)

```bash
flutter run -d chrome
```

### Select Specific Device

```bash
flutter devices  # List all available devices
flutter run -d <device_id>
```

## Development

### Hot Reload

While the app is running:
- Press `r` for hot reload
- Press `R` for hot restart
- Press `q` to quit

### Code Analysis

Run static analysis:
```bash
flutter analyze
```

### Code Formatting

Format all Dart files:
```bash
flutter format lib/
```

### Running Tests

Run all tests:
```bash
flutter test
```

Run specific test file:
```bash
flutter test test/mood_repository_test.dart
```

Run tests with coverage:
```bash
flutter test --coverage
```

## Building for Production

### Android APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (for Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

### iOS

```bash
flutter build ios --release
```

Then open `ios/Runner.xcworkspace` in Xcode to archive and upload.

## Troubleshooting

### Issue: "Command not found: flutter"

**Solution**: Add Flutter to your PATH
```bash
export PATH="$PATH:`pwd`/flutter/bin"
```

### Issue: "Gradle build failed"

**Solution**:
1. Delete `android/.gradle` folder
2. Run `flutter clean`
3. Run `flutter pub get`
4. Try again

### Issue: "CocoaPods not installed" (iOS)

**Solution**:
```bash
sudo gem install cocoapods
cd ios
pod install
cd ..
```

### Issue: "Execution failed for task ':app:processDebugResources'"

**Solution**:
```bash
flutter clean
flutter pub get
cd android
./gradlew clean
cd ..
flutter run
```

### Issue: "Hive Box is already open"

**Solution**:
- Uninstall and reinstall the app
- Or clear app data

## Project Structure

```
daily-moo-tracker/
├── android/                 # Android-specific files
├── ios/                     # iOS-specific files
├── lib/                     # Main application code
│   ├── core/               # Shared code
│   ├── features/           # Feature modules
│   └── main.dart           # App entry point
├── test/                    # Unit and widget tests
├── assets/                  # Images, fonts, etc.
├── pubspec.yaml            # Dependencies
└── README.md               # Documentation
```

## Environment Setup

### Android

1. Install Android Studio
2. Install Android SDK (API 21 or higher)
3. Create an Android Virtual Device (AVD)

### iOS (macOS only)

1. Install Xcode from Mac App Store
2. Install Xcode Command Line Tools:
   ```bash
   xcode-select --install
   ```
3. Accept licenses:
   ```bash
   sudo xcodebuild -license accept
   ```

## IDE Configuration

### VS Code

Recommended extensions:
- Flutter (Dart Code)
- Dart
- Error Lens
- Better Comments

Settings (`.vscode/settings.json`):
```json
{
  "dart.flutterSdkPath": "/path/to/flutter",
  "dart.lineLength": 80,
  "editor.formatOnSave": true,
  "editor.rulers": [80]
}
```

### Android Studio

1. Install Flutter plugin
2. Install Dart plugin
3. Restart Android Studio
4. Configure Flutter SDK path in Preferences

## Performance Tips

1. Use `const` constructors where possible
2. Enable DevTools for performance profiling
3. Use `flutter run --profile` for performance testing
4. Avoid unnecessary rebuilds with proper state management

## Debugging

### Enable Debug Mode

```bash
flutter run --debug
```

### Open DevTools

While app is running:
```bash
flutter pub global activate devtools
flutter pub global run devtools
```

### Debug Print

Use `debugPrint()` instead of `print()` for debug messages.

## Continuous Integration

### GitHub Actions

Example workflow (`.github/workflows/flutter.yml`):

```yaml
name: Flutter CI

on: [push, pull_request]

jobs:
  build:
    runs-on: ubuntu-latest

    steps:
    - uses: actions/checkout@v2
    - uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.0.0'
    - run: flutter pub get
    - run: flutter test
    - run: flutter build apk
```

## Support

If you encounter any issues:
1. Check Flutter documentation: https://flutter.dev/docs
2. Check package documentation
3. Search existing issues on GitHub
4. Create a new issue with details

## Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Documentation](https://dart.dev/guides)
- [Riverpod Documentation](https://riverpod.dev/)
- [Hive Documentation](https://docs.hivedb.dev/)
- [fl_chart Documentation](https://github.com/imaNNeoFighT/fl_chart)

---

**Happy Coding! 🚀**
