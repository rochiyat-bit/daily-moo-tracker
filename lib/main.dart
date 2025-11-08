import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/theme/app_theme.dart';
import 'features/mood_tracking/data/models/mood_entry_model.dart';
import 'features/mood_tracking/data/models/settings_model.dart';
import 'features/mood_tracking/data/datasources/local_data_source.dart';
import 'features/mood_tracking/presentation/providers/settings_provider.dart';
import 'features/mood_tracking/presentation/providers/mood_provider.dart';
import 'features/mood_tracking/presentation/screens/dashboard_screen.dart';
import 'features/mood_tracking/presentation/screens/add_mood_screen.dart';
import 'features/mood_tracking/presentation/screens/calendar_screen.dart';
import 'features/mood_tracking/presentation/screens/statistics_screen.dart';
import 'features/mood_tracking/presentation/screens/history_screen.dart';
import 'features/mood_tracking/presentation/screens/settings_screen.dart';
import 'features/mood_tracking/domain/entities/mood_entry.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive Adapters
  Hive.registerAdapter(MoodEntryModelAdapter());
  Hive.registerAdapter(SettingsModelAdapter());

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize local data source
      final localDataSource = ref.read(localDataSourceProvider);
      await localDataSource.init();

      // Load settings
      await ref.read(settingsProvider.notifier).loadSettings();

      // Load mood entries
      await ref.read(moodEntriesProvider.notifier).loadEntries();

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('Error initializing app: $e');
      // Show error and still mark as initialized to prevent infinite loading
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Loading...',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Daily Mood Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute: '/',
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
        );

      case '/add-mood':
        final args = settings.arguments;
        MoodEntry? existingEntry;

        if (args is MoodEntry) {
          existingEntry = args;
        } else if (args is Map<String, dynamic>) {
          // Handle arguments from quick mood selection
          existingEntry = null;
        }

        return MaterialPageRoute(
          builder: (_) => AddMoodScreen(existingEntry: existingEntry),
        );

      case '/calendar':
        return MaterialPageRoute(
          builder: (_) => const CalendarScreen(),
        );

      case '/statistics':
        return MaterialPageRoute(
          builder: (_) => const StatisticsScreen(),
        );

      case '/history':
        return MaterialPageRoute(
          builder: (_) => const HistoryScreen(),
        );

      case '/settings':
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('Route not found: ${settings.name}'),
            ),
          ),
        );
    }
  }
}
