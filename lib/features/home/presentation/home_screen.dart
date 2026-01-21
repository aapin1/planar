import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:lottie/lottie.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/domain/generation_provider.dart';
import 'package:spec_architect/features/home/domain/generation_state.dart';
import 'package:spec_architect/features/home/presentation/widgets/breathing_action_button.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_text_field.dart';

/// The home screen of the application
/// This is where users can input their app idea
class HomeScreen extends ConsumerStatefulWidget {
  /// Creates a new [HomeScreen] instance
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Controller for the text field
  final TextEditingController _textController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    
    // Add listener to update the prompt in the provider when the text changes
    _textController.addListener(() {
      ref.read(generationProvider.notifier).updatePrompt(_textController.text);
    });
  }
  
  @override
  void dispose() {
    // Dispose the text controller
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get the screen size
    final size = MediaQuery.of(context).size;
    
    // Get the theme
    final theme = Theme.of(context);
    
    // Watch the generation state
    final generationState = ref.watch(generationProvider);
    
    // Build the screen based on the generation status
    return Scaffold(
      // Use a gradient background
      body: Container(
        // Apply the gradient background
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        // Add the content
        child: SafeArea(
          // Use a stack to overlay the loading screen
          child: Stack(
            children: [
              // Main content
              _buildMainContent(context, size, theme),
              
              // Loading overlay
              if (generationState.status == GenerationStatus.loading)
                _buildLoadingOverlay(context, generationState),
            ],
          ),
        ),
      ),
    );
  }
  
  /// Builds the main content of the screen
  Widget _buildMainContent(BuildContext context, Size size, ThemeData theme) {
    return Column(
      children: [
        // App bar with logo
        _buildAppBar(theme),
        
        // Main content area
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title and description
                  FadeInDown(
                    duration: AppConstants.mediumAnimationDuration,
                    child: Text(
                      'Turn your app idea into a detailed spec',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  FadeInDown(
                    delay: const Duration(milliseconds: 100),
                    duration: AppConstants.mediumAnimationDuration,
                    child: Text(
                      'Speak or type your app idea, and let AI generate a comprehensive technical specification',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  
                  const SizedBox(height: 48),
                  
                  // Microphone button
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    duration: AppConstants.mediumAnimationDuration,
                    child: BreathingActionButton(
                      size: 100,
                      iconSize: 40,
                      onPressed: _handleMicrophonePressed,
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Text field for typing
                  FadeInUp(
                    delay: const Duration(milliseconds: 300),
                    duration: AppConstants.mediumAnimationDuration,
                    child: SizedBox(
                      width: size.width > 600 ? 600 : size.width * 0.9,
                      child: GlassTextField(
                        controller: _textController,
                        hintText: 'Or type your app idea here...',
                        maxLines: 5,
                        onSubmitted: (_) => _handleGeneratePressed(),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Generate button
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    duration: AppConstants.mediumAnimationDuration,
                    child: ElevatedButton(
                      onPressed: _handleGeneratePressed,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: const Text('Generate Specification'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
  
  /// Builds the app bar with the logo
  Widget _buildAppBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Logo
          Text(
            AppConstants.appName,
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.electricCyan,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const Spacer(),
          
          // Settings button
          IconButton(
            onPressed: () {
              // Navigate to settings screen
              context.pushNamed('settings');
            },
            icon: const Icon(
              Iconsax.setting_2,
              color: AppColors.textSecondary,
            ),
          ),
          
          // GitHub link
          IconButton(
            onPressed: () {
              // Open GitHub link
            },
            icon: const Icon(
              Iconsax.code_circle,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
  
  /// Builds the loading overlay
  Widget _buildLoadingOverlay(BuildContext context, GenerationState state) {
    // Get the theme
    final theme = Theme.of(context);
    
    // Get the thinking message
    final thinkingMessage = ref.read(generationProvider.notifier).getThinkingMessage();
    
    return Container(
      // Cover the entire screen
      width: double.infinity,
      height: double.infinity,
      // Use a semi-transparent background
      color: AppColors.deepMidnightBlue.withOpacity(0.9),
      // Center the content
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Lottie animation
            SizedBox(
              width: 200,
              height: 200,
              child: Lottie.network(
                'https://assets5.lottiefiles.com/packages/lf20_yt7b7vg3.json',
                fit: BoxFit.contain,
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Thinking message
            Text(
              thinkingMessage,
              style: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.electricCyan,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 16),
            
            // Progress indicator
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                value: state.progress,
                backgroundColor: AppColors.surfaceLight,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.electricCyan),
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Cancel button
            GlassContainer(
              borderRadius: BorderRadius.circular(8),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              child: TextButton(
                onPressed: () {
                  // Reset the generation state
                  ref.read(generationProvider.notifier).reset();
                },
                child: Text(
                  'Cancel',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Handles the microphone button press
  void _handleMicrophonePressed() {
    // TODO: Implement speech-to-text functionality
    // For now, just show a snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Speech recognition not implemented yet'),
        backgroundColor: AppColors.neonPurple,
      ),
    );
  }
  
  /// Handles the generate button press
  void _handleGeneratePressed() async {
    print('Generate button pressed');
    try {
      // Get the current generation state
      final generationState = ref.read(generationProvider);
      print('Current prompt: ${generationState.prompt}');
      
      // Check if the prompt is empty
      if (generationState.prompt.trim().isEmpty) {
        // Show a snackbar if the prompt is empty
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter an app idea'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      
      print('Starting generation process...');
      // Generate the specification
      await ref.read(generationProvider.notifier).generateSpecification();
      print('Generation completed');
      
      // Get the updated generation state
      final updatedState = ref.read(generationProvider);
      print('Updated state status: ${updatedState.status}');
      
      // Check if the generation was successful
      if (updatedState.status == GenerationStatus.success) {
        print('Generation successful, navigating to result screen');
        // Navigate to the result screen with the specification
        context.go(AppConstants.resultRoute, extra: updatedState.specification);
      } else if (updatedState.status == GenerationStatus.error) {
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${updatedState.errorMessage}'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 10),
          ),
        );
        print('Error: ${updatedState.errorMessage}');
      }
    } catch (e) {
      print('Exception in _handleGeneratePressed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unexpected error: $e'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 10),
        ),
      );
    }
  }
}
