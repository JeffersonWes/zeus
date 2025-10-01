import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';
import 'core/services/websocket_provider.dart';
import 'core/widgets/websocket_status_indicator.dart';
import 'core/models/auth_models.dart';
import 'features/auth/presentation/providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.userBox);
  await Hive.openBox(AppConstants.cacheBox);
  await Hive.openBox(AppConstants.settingsBox);

  // Initialize app configuration
  await AppConfig.initialize(environment: 'development'); // Change to 'production' for production builds
  
  // Initialize services
  await StorageService.init();
  await NotificationService.init();

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    const ProviderScope(
      child: AcadSyncApp(),
    ),
  );
}

class AcadSyncApp extends ConsumerStatefulWidget {
  const AcadSyncApp({super.key});

  @override
  ConsumerState<AcadSyncApp> createState() => _AcadSyncAppState();
}

class _AcadSyncAppState extends ConsumerState<AcadSyncApp> {
  @override
  void initState() {
    super.initState();
    // WebSocket will be initialized in build method via ref.listen
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Listen to auth state changes for WebSocket management
    ref.listen<AuthState>(authProvider, (previous, next) {
      final webSocketService = ref.read(webSocketServiceProvider);
      
      if (next.isAuthenticated) {
        // Connect WebSocket when user is authenticated
        webSocketService.connect();
      } else {
        // Disconnect WebSocket when user logs out
        webSocketService.disconnect();
      }
    });

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      
      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      
      // Router configuration
      routerConfig: router,
      
      // Localization
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('hi', 'IN'),
      ],
      
      // Builder for global configurations
      builder: (context, child) {
        return WebSocketStatusSnackbar(
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: MediaQuery.of(context).textScaler.clamp(
                minScaleFactor: 0.8,
                maxScaleFactor: 1.2,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

// Theme Mode Provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (ref) => ThemeModeNotifier(),
);

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(ThemeMode.system) {
    _loadThemeMode();
  }

  void _loadThemeMode() async {
    final themeIndex = StorageService.getInt(AppConstants.themeKey) ?? 0;
    state = ThemeMode.values[themeIndex];
  }

  void setThemeMode(ThemeMode themeMode) async {
    state = themeMode;
    await StorageService.setInt(AppConstants.themeKey, themeMode.index);
  }

  void toggleTheme() {
    switch (state) {
      case ThemeMode.light:
        setThemeMode(ThemeMode.dark);
        break;
      case ThemeMode.dark:
        setThemeMode(ThemeMode.light);
        break;
      case ThemeMode.system:
        setThemeMode(ThemeMode.light);
        break;
    }
  }
}
