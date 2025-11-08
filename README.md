# Daily Mood Tracker 📊

A production-ready Flutter mobile application for tracking daily emotional states and gaining insights into emotional well-being.

## ✨ Features

### Core Functionality
- **Mood Tracking**: Log daily moods with 5 levels (Very Bad, Bad, Neutral, Good, Very Good)
- **Rich Entries**: Add notes (up to 500 characters) and activity tags to mood entries
- **Calendar View**: Visual monthly calendar showing mood history
- **Statistics & Analytics**:
  - Line charts showing mood trends over time
  - Mood distribution analysis
  - Activity correlation insights
  - Weekly, monthly, and yearly views
- **History**: Searchable list of all mood entries with filtering
- **Mood Streak**: Track consecutive days of mood logging

### Additional Features
- **Dark/Light Theme**: Toggle between themes or use system default
- **Daily Reminders**: Customizable notification reminders
- **Data Export**: Export mood data as JSON or CSV
- **Data Sharing**: Share mood reports
- **Offline-First**: All data stored locally with Hive database
- **Responsive Design**: Works on phones and tablets
- **Smooth Animations**: Polished 60fps animations throughout

## 🏗️ Architecture

This app follows **Clean Architecture** principles with **MVVM** pattern:

```
lib/
├── core/                          # Shared code across features
│   ├── constants/                 # App-wide constants
│   ├── theme/                     # Theme configuration
│   ├── utils/                     # Utility functions
│   └── widgets/                   # Reusable widgets
├── features/
│   └── mood_tracking/
│       ├── data/                  # Data layer
│       │   ├── models/            # Hive data models
│       │   ├── datasources/       # Local data source
│       │   └── repositories/      # Repository implementations
│       ├── domain/                # Domain layer
│       │   ├── entities/          # Business entities
│       │   └── repositories/      # Repository interfaces
│       └── presentation/          # Presentation layer
│           ├── providers/         # Riverpod state management
│           ├── screens/           # UI screens
│           └── widgets/           # Feature-specific widgets
└── main.dart                      # App entry point
```

## 🛠️ Tech Stack

- **Flutter SDK**: Latest stable version
- **Dart**: Latest stable version
- **State Management**: Riverpod 2.x
- **Local Database**: Hive (offline-first approach)
- **Charts**: fl_chart for data visualization
- **UI**: Material Design 3
- **Fonts**: Google Fonts

## 📋 Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code with Flutter extensions
- iOS development tools (for iOS build)

## 🚀 Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/rochiyat-bit/daily-moo-tracker.git
cd daily-moo-tracker
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Generate code (if needed)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Run the app

```bash
flutter run
```

## 📱 Screens

1. **Dashboard/Home**: Quick mood entry, weekly summary, statistics
2. **Add/Edit Mood**: Detailed mood entry with notes and activities
3. **Calendar**: Monthly calendar view of mood history
4. **Statistics**: Charts and analytics for mood patterns
5. **History**: Searchable list of all entries
6. **Settings**: Theme, notifications, and app preferences

## 🎨 Color Palette

| Mood Level | Color | Hex Code |
|------------|-------|----------|
| Very Bad   | Red   | #EF5350  |
| Bad        | Orange| #FF9800  |
| Neutral    | Yellow| #FFC107  |
| Good       | Light Green | #8BC34A |
| Very Good  | Green | #4CAF50  |

## 🧪 Testing

Run unit and widget tests:

```bash
flutter test
```

Run tests with coverage:

```bash
flutter test --coverage
```

## 📦 Build

### Android

```bash
flutter build apk --release
```

### iOS

```bash
flutter build ios --release
```

## 🗄️ Database Schema

### MoodEntry
```dart
{
  id: String (UUID)
  date: DateTime
  moodLevel: int (1-5)
  moodLabel: String
  note: String?
  activities: List<String>
  photoPath: String?
  createdAt: DateTime
  updatedAt: DateTime
}
```

### Settings
```dart
{
  themeMode: String (light/dark/system)
  notificationEnabled: bool
  notificationTime: String (HH:mm)
  firstDayOfWeek: int
  defaultActivities: List<String>
}
```

## 🔧 Configuration

### Notifications

To enable notifications, ensure you have the proper permissions set:

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>UIBackgroundModes</key>
<array>
    <string>fetch</string>
    <string>remote-notification</string>
</array>
```

## 📝 Code Quality

The project follows:
- Null safety enabled
- Flutter style guide
- Clean code principles
- Proper error handling
- Comprehensive comments

Run analysis:

```bash
flutter analyze
```

Format code:

```bash
flutter format lib/
```

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Author

**Your Name**
- GitHub: [@rochiyat-bit](https://github.com/rochiyat-bit)

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Riverpod for state management
- fl_chart for beautiful charts
- Hive for local storage
- All open-source contributors

## 📸 Screenshots

*Add screenshots of your app here*

## 🔮 Future Enhancements

- [ ] Cloud sync with Firebase
- [ ] Multi-language support (i18n)
- [ ] Home screen widget
- [ ] Advanced mood insights with AI
- [ ] Social sharing features
- [ ] Mood patterns prediction
- [ ] Integration with health apps

## 💡 Tips for Users

1. Log your mood consistently for better insights
2. Add notes to remember what influenced your mood
3. Use activity tags to identify patterns
4. Review statistics regularly to understand your emotional trends
5. Set daily reminders to never miss a day

## ⚠️ Troubleshooting

### Common Issues

**1. Build errors after cloning**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

**2. Hive database errors**
```bash
# Clear app data or uninstall and reinstall
```

**3. State not updating**
```bash
# Ensure you're using ref.watch() for consumers
```

## 📞 Support

If you encounter any issues or have questions:
- Open an issue on GitHub
- Contact: your.email@example.com

---

**Made with ❤️ using Flutter**
