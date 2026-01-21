import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/core/routing/app_router.dart';
import 'package:spec_architect/core/theme/app_theme.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: '.env');
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // Set system UI overlay style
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
    
    // Create the app with the router and theme
    return MaterialApp.router(
      // Set the title
      title: AppConstants.appName,
      
      // Set the theme
      theme: AppTheme.getLightTheme(context),
      darkTheme: AppTheme.getDarkTheme(context),
      themeMode: ThemeMode.dark, // Always use dark theme
      
      // Set the router configuration
      routerConfig: router,
      
      // Disable the debug banner
      debugShowCheckedModeBanner: false,
    );
  }
}
