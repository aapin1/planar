/// Contains all the constants used in the application
class AppConstants {
  // App information
  static const String appName = 'SpecArchitect';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Generate detailed technical specifications from app ideas';
  
  // Route names
  static const String homeRoute = '/';
  static const String resultRoute = '/result';
  static const String settingsRoute = '/settings';
  
  // Animation durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 500);
  static const Duration longAnimationDuration = Duration(milliseconds: 800);

  // Local storage keys
  static const String hasGeneratedSpecKey = 'planar_has_generated_spec';
  
  // Loading screen messages
  static const List<String> loadingMessages = [
    'Analyzing architecture...',
    'Selecting tech stack...',
    'Drafting security protocols...',
    'Designing database schema...',
    'Planning API endpoints...',
    'Configuring authentication flows...',
    'Optimizing performance metrics...',
    'Structuring component hierarchy...',
    'Mapping user journeys...',
    'Finalizing technical blueprint...',
  ];
  
}
