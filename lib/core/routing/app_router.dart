import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/features/home/presentation/architect_screen.dart';
import 'package:spec_architect/features/result/presentation/result_screen_v2.dart';
import 'package:spec_architect/features/settings/presentation/settings_screen.dart';
import 'package:spec_architect/screens/api_test_screen.dart';

// Provider for the router
final routerProvider = Provider<GoRouter>((ref) {
  return AppRouter.router;
});

/// Handles the application routing
class AppRouter {
  // Private constructor to prevent instantiation
  AppRouter._();
  
  /// The GoRouter instance for the app
  static final router = GoRouter(
    initialLocation: AppConstants.homeRoute,
    debugLogDiagnostics: true,
    routes: [
      // Home route - Planar AI Consultative Architect
      GoRoute(
        path: AppConstants.homeRoute,
        name: 'home',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ArchitectScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Fade transition for the home screen
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      ),
      
      // Result route - Mission Control Dashboard
      GoRoute(
        path: AppConstants.resultRoute,
        name: 'result',
        pageBuilder: (context, state) {
          // Extract the specification from the extra data
          final specification = state.extra as String?;
          
          return CustomTransitionPage(
            key: state.pageKey,
            child: ResultScreenV2(specification: specification ?? ''),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              // Smooth fade and scale transition for seamless feel
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOut,
                ),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOut,
                    ),
                  ),
                  child: child,
                ),
              );
            },
          );
        },
      ),
      
      // Settings route
      GoRoute(
        path: AppConstants.settingsRoute,
        name: 'settings',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SettingsScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Slide and fade transition for the settings screen
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            final tween = Tween(begin: begin, end: end);
            final offsetAnimation = animation.drive(tween);
            
            return SlideTransition(
              position: offsetAnimation,
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          },
        ),
      ),
      
      // API Test route
      GoRoute(
        path: '/api-test',
        name: 'api-test',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ApiTestScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
        ),
      ),
    ],
    
    // Error handler
    errorPageBuilder: (context, state) {
      return MaterialPage(
        key: state.pageKey,
        child: Scaffold(
          body: Center(
            child: Text(
              'Error: ${state.error}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ),
      );
    },
  );
}
