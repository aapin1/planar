import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/core/routing/app_router.dart';
import 'package:spec_architect/core/theme/app_theme.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/stripe_service.dart';

Future<void> _initializeApp() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (!kIsWeb) {
    await StripeService.initialize();
  }
}

late final Future<void> _appInitialization;

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  _appInitialization = _initializeApp();

  // Set preferred orientations (mobile only)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Set system UI overlay style (mobile only)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Run the app
  runApp(
    // Wrap the app with ProviderScope for Riverpod
    const ProviderScope(
      child: SpecArchitectApp(),
    ),
  );
}

/// The main app widget
class SpecArchitectApp extends ConsumerWidget {
  /// Creates a new [SpecArchitectApp] instance
  const SpecArchitectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get the router from the provider
    final router = ref.watch(routerProvider);
    
    return FutureBuilder<void>(
      future: _appInitialization,
      builder: (context, initSnapshot) {
        final theme = AppTheme.getLightTheme(context);
        final darkTheme = AppTheme.getDarkTheme(context);

        if (initSnapshot.connectionState != ConnectionState.done) {
          return _buildLoadingApp(
            theme: theme,
            darkTheme: darkTheme,
            message: 'Loading Planar AI...'
          );
        }

        if (initSnapshot.hasError) {
          return _buildErrorApp(
            theme: theme,
            darkTheme: darkTheme,
            error: initSnapshot.error,
          );
        }

        return MaterialApp.router(
          title: AppConstants.appName,
          theme: theme,
          darkTheme: darkTheme,
          themeMode: ThemeMode.dark,
          routerConfig: router,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }

  Widget _buildLoadingApp({
    required ThemeData theme,
    required ThemeData darkTheme,
    required String message,
  }) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: theme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.deepMidnightBlue,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorApp({
    required ThemeData theme,
    required ThemeData darkTheme,
    Object? error,
  }) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: theme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.dark,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.deepMidnightBlue,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Startup failed',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  error?.toString() ?? 'Unknown error',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
