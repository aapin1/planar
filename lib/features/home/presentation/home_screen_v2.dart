import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:animate_do/animate_do.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/domain/generation_provider.dart';
import 'package:spec_architect/features/home/domain/generation_state.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';

/// The refined Home Screen with Deep Space Glassmorphism design
/// Features: Animated mic button, glass input field, shiny generate button
class HomeScreenV2 extends ConsumerStatefulWidget {
  const HomeScreenV2({super.key});

  @override
  ConsumerState<HomeScreenV2> createState() => _HomeScreenV2State();
}

class _HomeScreenV2State extends ConsumerState<HomeScreenV2>
    with TickerProviderStateMixin {
  // Text controller for the input field
  final TextEditingController _textController = TextEditingController();
  
  // Focus node for the input field to track focus state
  final FocusNode _focusNode = FocusNode();
  
  // Track if the input field is focused for glow effect
  bool _isFocused = false;
  
  // Track if mic is listening for pulse animation
  bool _isListening = false;
  
  // Animation controller for the generate button hover effect
  late AnimationController _buttonScaleController;
  late Animation<double> _buttonScaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Initialize the button scale animation controller
    _buttonScaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    // Create a scale animation from 1.0 to 1.05
    _buttonScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _buttonScaleController, curve: Curves.easeOut),
    );
    
    // Listen to focus changes for the input field glow effect
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    // Clean up controllers and focus node
    _textController.dispose();
    _focusNode.dispose();
    _buttonScaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the generation state for loading/error states
    final generationState = ref.watch(generationProvider);
    
    // Get screen size for responsive layout
    final screenSize = MediaQuery.of(context).size;
    final isDesktop = screenSize.width > 800;
    
    return Scaffold(
      // Remove default background to use custom gradient
      backgroundColor: Colors.transparent,
      body: Container(
        // Apply the Deep Space gradient background
        decoration: const BoxDecoration(
          gradient: AppColors.deepSpaceGradient,
        ),
        child: Stack(
          children: [
            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 80 : 24,
                    vertical: 40,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // App title with fade-in animation
                      FadeInDown(
                        duration: const Duration(milliseconds: 800),
                        child: _buildTitle(),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Subtitle with fade-in animation
                      FadeInDown(
                        delay: const Duration(milliseconds: 200),
                        duration: const Duration(milliseconds: 800),
                        child: _buildSubtitle(),
                      ),
                      
                      const SizedBox(height: 60),
                      
                      // Mic button with avatar glow
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        duration: const Duration(milliseconds: 800),
                        child: _buildMicButton(),
                      ),
                      
                      const SizedBox(height: 40),
                      
                      // Glass input field
                      FadeInUp(
                        delay: const Duration(milliseconds: 600),
                        duration: const Duration(milliseconds: 800),
                        child: _buildGlassInputField(isDesktop),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Shiny generate button
                      FadeInUp(
                        delay: const Duration(milliseconds: 800),
                        duration: const Duration(milliseconds: 800),
                        child: _buildShinyGenerateButton(generationState),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Loading overlay when generating
            if (generationState.status == GenerationStatus.loading)
              _buildLoadingOverlay(generationState),
          ],
        ),
      ),
    );
  }

  /// Builds the main title with Inter font and cyan accent
  Widget _buildTitle() {
    return Text(
      'SpecArchitect',
      style: GoogleFonts.inter(
        fontSize: 48,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
        letterSpacing: -0.5,
      ),
    );
  }

  /// Builds the subtitle with muted gray-blue color
  Widget _buildSubtitle() {
    return Text(
      'Transform your app idea into a production-ready architecture',
      textAlign: TextAlign.center,
      style: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w300,
        color: AppColors.textSecondary,
      ),
    );
  }

  /// Builds the animated mic button with AvatarGlow effect
  Widget _buildMicButton() {
    return AvatarGlow(
      // Enable glow animation when listening
      animate: _isListening,
      // Cyan glow color
      glowColor: AppColors.electricCyan,
      // Glow radius
      glowRadiusFactor: 0.4,
      // Duration of the glow animation
      duration: const Duration(milliseconds: 2000),
      // Repeat the animation
      repeat: true,
      child: GestureDetector(
        onTap: _handleMicTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            // Gradient background for the mic button
            gradient: AppColors.accentGradient,
            shape: BoxShape.circle,
            // Add cyan glow shadow when listening
            boxShadow: _isListening ? AppColors.cyanGlow : [
              BoxShadow(
                color: AppColors.electricCyan.withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            _isListening ? Iconsax.microphone : Iconsax.microphone_2,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }

  /// Builds the glass input field with animated hint text
  Widget _buildGlassInputField(bool isDesktop) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isDesktop ? 600 : double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        // Add cyan glow when focused
        boxShadow: _isFocused ? AppColors.cyanGlowSubtle : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              // Glass fill color
              color: AppColors.glassFill,
              borderRadius: BorderRadius.circular(16),
              // Animated border color based on focus state
              border: Border.all(
                color: _isFocused 
                    ? AppColors.electricCyan.withOpacity(0.5)
                    : AppColors.glassBorder,
                width: _isFocused ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                // Input field
                Expanded(
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    style: GoogleFonts.inter(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                    maxLines: 3,
                    minLines: 1,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      // Use animated hint text when not focused and empty
                      hintText: _textController.text.isEmpty && !_isFocused
                          ? null
                          : 'Describe your app idea...',
                      hintStyle: GoogleFonts.inter(
                        color: AppColors.textSecondary.withOpacity(0.5),
                        fontSize: 16,
                      ),
                    ),
                    onChanged: (value) {
                      // Update the prompt in the provider
                      ref.read(generationProvider.notifier).updatePrompt(value);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the shiny generate button with gradient and scale animation
  Widget _buildShinyGenerateButton(GenerationState state) {
    final isLoading = state.status == GenerationStatus.loading;
    
    return MouseRegion(
      // Scale up on hover
      onEnter: (_) => _buttonScaleController.forward(),
      onExit: (_) => _buttonScaleController.reverse(),
      child: AnimatedBuilder(
        animation: _buttonScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _buttonScaleAnimation.value,
            child: GestureDetector(
              onTap: isLoading ? null : _handleGenerate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  // Shiny gradient (Cyan to Blue)
                  gradient: isLoading ? null : AppColors.shinyButtonGradient,
                  color: isLoading ? AppColors.textSecondary.withOpacity(0.3) : null,
                  borderRadius: BorderRadius.circular(12),
                  // Subtle glow effect
                  boxShadow: isLoading ? null : [
                    BoxShadow(
                      color: AppColors.electricCyan.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLoading)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.textPrimary,
                          ),
                        ),
                      )
                    else
                      Icon(
                        Iconsax.magic_star,
                        color: Colors.white,
                        size: 20,
                      ),
                    const SizedBox(width: 12),
                    Text(
                      isLoading ? 'Generating...' : 'Generate Architecture',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the loading overlay with animated thinking messages
  Widget _buildLoadingOverlay(GenerationState state) {
    // List of thinking messages to cycle through
    final thinkingMessages = [
      'Constructing Architecture...',
      'Drafting Security Protocols...',
      'Designing Data Models...',
      'Optimizing Performance...',
      'Finalizing Spec...',
    ];
    
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pulsating logo/icon
              Pulse(
                infinite: true,
                duration: const Duration(milliseconds: 1500),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: AppColors.accentGradient,
                    shape: BoxShape.circle,
                    boxShadow: AppColors.cyanGlow,
                  ),
                  child: const Icon(
                    Iconsax.cpu,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Animated thinking text
              DefaultTextStyle(
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.electricCyan,
                ),
                child: AnimatedTextKit(
                  animatedTexts: thinkingMessages.map((msg) => 
                    TypewriterAnimatedText(
                      msg,
                      speed: const Duration(milliseconds: 80),
                    ),
                  ).toList(),
                  repeatForever: true,
                  pause: const Duration(milliseconds: 1000),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Progress indicator
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  value: state.progress,
                  backgroundColor: AppColors.glassBorder,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.electricCyan,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Handles mic button tap - toggles listening state
  void _handleMicTap() {
    setState(() {
      _isListening = !_isListening;
    });
    
    // Haptic feedback
    HapticFeedback.mediumImpact();
    
    // Show snackbar for now (speech recognition not implemented)
    if (_isListening) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Voice input coming soon...',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          backgroundColor: AppColors.neonPurple,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      
      // Auto-stop listening after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _isListening = false;
          });
        }
      });
    }
  }

  /// Handles generate button tap
  Future<void> _handleGenerate() async {
    // Get the current prompt
    final prompt = _textController.text.trim();
    
    // Validate prompt is not empty
    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter an app idea first',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }
    
    // Haptic feedback
    HapticFeedback.mediumImpact();
    
    // Update the prompt in the provider
    ref.read(generationProvider.notifier).updatePrompt(prompt);
    
    // Generate the specification
    await ref.read(generationProvider.notifier).generateSpecification();
    
    // Check if generation was successful
    final state = ref.read(generationProvider);
    
    if (state.status == GenerationStatus.success) {
      // Navigate to the result page with the specification
      if (mounted) {
        context.go(AppConstants.resultRoute, extra: state.specification);
      }
    } else if (state.status == GenerationStatus.error) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.errorMessage ?? 'Failed to generate specification',
              style: GoogleFonts.inter(color: Colors.white),
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }
}
