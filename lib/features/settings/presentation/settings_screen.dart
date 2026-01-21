import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';

/// Settings screen for the application
/// This is where users can view app information
class SettingsScreen extends ConsumerStatefulWidget {
  /// Creates a new [SettingsScreen] instance
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    // Get the theme
    final theme = Theme.of(context);
    
    // Build the screen
    return Scaffold(
      // Use a gradient background
      body: Container(
        // Apply the gradient background
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        // Add the content
        child: SafeArea(
          child: Column(
            children: [
              // App bar with back button
              _buildAppBar(theme),
              
              // Main content
              Expanded(
                child: _buildContent(theme),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  /// Builds the app bar with back button
  Widget _buildAppBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => context.go('/'),
            icon: const Icon(
              Iconsax.arrow_left,
              color: AppColors.textPrimary,
            ),
          ),
          
          // Title
          Text(
            'Settings',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  /// Builds the main content of the screen
  Widget _buildContent(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // About section
          Text(
            'About',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.electricCyan,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // About content
          GlassContainer(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App name
                Text(
                  'Planar AI',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Description
                Text(
                  'Planar AI is a consultative AI architect that helps you design and plan your applications. Simply describe your app idea and Planar AI will generate a complete architecture specification.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Version
                Text(
                  'Version 1.0.0',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // How to use section
          Text(
            'How to Use',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.electricCyan,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // How to use content
          GlassContainer(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Steps
                Text(
                  '1. Describe your app idea in the text field or use voice input\n'
                  '2. Answer any clarifying questions from Planar AI\n'
                  '3. Review and copy the generated architecture specification\n'
                  '4. Paste the specification into Cursor or Windsurf to build your app',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
