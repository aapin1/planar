import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:animate_do/animate_do.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:avatar_glow/avatar_glow.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/domain/conversation_state.dart';
import 'package:spec_architect/features/home/domain/architect_provider.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';
import 'package:spec_architect/features/home/presentation/widgets/clarification_card.dart';
import 'package:spec_architect/features/credits/domain/credits_provider.dart';
import 'package:spec_architect/features/credits/presentation/credit_counter.dart';
import 'package:spec_architect/features/credits/presentation/refill_modal.dart';
import 'package:spec_architect/services/auth_service.dart';
import 'package:spec_architect/services/speech_service.dart';

/// The main Architect Screen - "Consultative Architect" interface
/// Implements the Interrogation Loop and Secrets Wizard features
class ArchitectScreen extends ConsumerStatefulWidget {
  const ArchitectScreen({super.key});

  @override
  ConsumerState<ArchitectScreen> createState() => _ArchitectScreenState();
}

class _ArchitectScreenState extends ConsumerState<ArchitectScreen>
    with TickerProviderStateMixin {
  // Text controller for the input field
  final TextEditingController _textController = TextEditingController();
  
  // Focus node for the input field
  final FocusNode _focusNode = FocusNode();
  
  // Track if the input field is focused
  bool _isFocused = false;
  
  // Track if mic is listening
  bool _isListening = false;
  
  // Animation controller for the generate button
  late AnimationController _buttonScaleController;
  late Animation<double> _buttonScaleAnimation;
  
  // Scroll controller for the conversation view
  final ScrollController _scrollController = ScrollController();
  
  // Speech service for voice input
  final SpeechService _speechService = SpeechService();

  // Auth service for sign-in gating
  final AuthService _authService = AuthService();
  
  // Transcribed text
  String _transcribedText = '';
  
  // Show transcription in progress
  bool _showTranscription = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize button scale animation
    _buttonScaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    
    _buttonScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _buttonScaleController, curve: Curves.easeOut),
    );
    
    // Listen to focus changes
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
    
    // Pre-initialize speech service so it's ready on first click (skip on web)
    if (!kIsWeb) {
      _initSpeechService();
    }
  }

  Widget _buildAuthGateCallout() {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.data != null) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            const SizedBox(height: 24),
            GlassContainer(
              padding: const EdgeInsets.all(16),
              borderRadius: BorderRadius.circular(14),
              child: Row(
                children: [
                  const Icon(
                    Iconsax.lock_1,
                    color: AppColors.electricCyan,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Sign in required to generate architectures.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _showAuthDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.electricCyan,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Sign in',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
  
  /// Pre-initialize speech service for faster first response
  Future<void> _initSpeechService() async {
    await _speechService.initialize();
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    _buttonScaleController.dispose();
    _scrollController.dispose();
    
    // Stop speech recognition if active
    if (_isListening) {
      _speechService.stopListening();
    }
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the architect conversation state
    final conversationState = ref.watch(architectProvider);
    
    // Get screen size for responsive layout
    final screenSize = MediaQuery.of(context).size;
    final isDesktop = screenSize.width > 800;
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Main content
          Container(
            // Apply the Deep Space gradient background
            decoration: const BoxDecoration(
              gradient: AppColors.deepSpaceGradient,
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Top bar with logo and settings
                  _buildTopBar(),
                  
                  // Main content area
                  Expanded(
                    child: _buildMainContent(conversationState, isDesktop),
                  ),
                ],
              ),
            ),

          ),
          
          // Transcription overlay (only visible when listening)
          if (_showTranscription)
            _buildTranscriptionOverlay(),
        ],
      ),
    );
  }

  /// Builds the top navigation bar
  Widget _buildTopBar() {
    return FadeInDown(
      duration: const Duration(milliseconds: 500),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            // Logo/Title
            Text(
              'Planar AI',
              style: GoogleFonts.inter(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            
            const Spacer(),
            
            // Credit counter (⚡️ balance)
            const CreditCounter(),
            
            const SizedBox(width: 12),
            
            // Settings button
            GestureDetector(
              onTap: () => context.go(AppConstants.settingsRoute),
              child: GlassContainer(
                padding: const EdgeInsets.all(10),
                borderRadius: BorderRadius.circular(10),
                child: const Icon(
                  Iconsax.setting_2,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the main content based on conversation phase
  Widget _buildMainContent(ConversationState state, bool isDesktop) {
    switch (state.phase) {
      case ConversationPhase.idle:
        return _buildIdleView(isDesktop);
      
      case ConversationPhase.analyzing:
        return _buildAnalyzingView();
      
      case ConversationPhase.clarifying:
        return _buildClarifyingView(state, isDesktop);
      
      case ConversationPhase.collectingSecrets:
        return _buildSecretsWizardView(state, isDesktop);
      
      case ConversationPhase.generating:
        return _buildGeneratingView(state);
      
      case ConversationPhase.complete:
        // Navigate to result screen
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.go(AppConstants.resultRoute, extra: state.specification);
        });
        return _buildGeneratingView(state);
      
      case ConversationPhase.error:
        return _buildErrorView(state, isDesktop);
    }
  }

  /// Builds the idle view - initial input screen
  Widget _buildIdleView(bool isDesktop) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 80 : 24,
          vertical: 40,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Title
            FadeInDown(
              duration: const Duration(milliseconds: 800),
              child: Text(
                'What do you want to build?',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: isDesktop ? 48 : 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Subtitle
            FadeInDown(
              delay: const Duration(milliseconds: 200),
              duration: const Duration(milliseconds: 800),
              child: Text(
                'Describe your app idea and I\'ll architect the perfect blueprint',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w300,
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            _buildAuthGateCallout(),
            
            const SizedBox(height: 60),
            
            // Mic button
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
            
            // Submit button
            FadeInUp(
              delay: const Duration(milliseconds: 800),
              duration: const Duration(milliseconds: 800),
              child: _buildSubmitButton(),
            ),
            
            const SizedBox(height: 16),
            
            // Pro tip hint
            FadeInUp(
              delay: const Duration(milliseconds: 900),
              duration: const Duration(milliseconds: 800),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Iconsax.magic_star,
                    color: AppColors.electricCyan.withOpacity(0.7),
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Pro tip: The more detail you provide, the better your blueprint',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textTertiary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 48),
            
            // Premium templates section
            FadeInUp(
              delay: const Duration(milliseconds: 1000),
              duration: const Duration(milliseconds: 800),
              child: _buildPremiumTemplatesSection(isDesktop),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Builds the quick templates section (no longer premium-gated)
  Widget _buildPremiumTemplatesSection(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Iconsax.flash_1,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Quick Templates',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // Template cards (all accessible, uses credits)
        SizedBox(
          width: isDesktop ? 600 : double.infinity,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _quickTemplates.map((template) {
              return _buildTemplateCard(template);
            }).toList(),
          ),
        ),
      ],
    );
  }
  
  /// Quick template data
  static const List<Map<String, String>> _quickTemplates = [
    {
      'id': 'saas',
      'name': 'SaaS Starter',
      'icon': 'building',
      'prompt': 'Build a SaaS application with user authentication, subscription billing, and admin dashboard',
    },
    {
      'id': 'ai_agent',
      'name': 'AI Agent',
      'icon': 'cpu',
      'prompt': 'Build an AI agent system with memory, tool-use, and multi-turn conversations',
    },
    {
      'id': 'ecommerce',
      'name': 'E-Commerce',
      'icon': 'cart',
      'prompt': 'Build an e-commerce platform with product catalog, cart, checkout, and order tracking',
    },
    {
      'id': 'social',
      'name': 'Social App',
      'icon': 'users',
      'prompt': 'Build a social app with user profiles, posts, comments, and real-time notifications',
    },
  ];
  
  /// Builds a template card (uses credits, not subscription)
  Widget _buildTemplateCard(Map<String, String> template) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        // Pre-fill the input with the template prompt
        _textController.text = template['prompt'] ?? '';
        _focusNode.requestFocus();
      },
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        width: 140,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Icon(
              _getTemplateIcon(template['icon'] ?? ''),
              color: AppColors.electricCyan,
              size: 20,
            ),
            
            const SizedBox(height: 12),
            
            // Template name
            Text(
              template['name'] ?? '',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Gets the icon for a template
  IconData _getTemplateIcon(String iconKey) {
    switch (iconKey) {
      case 'building':
        return Iconsax.building;
      case 'cpu':
        return Iconsax.cpu;
      case 'cart':
      case 'shopping_cart':
        return Iconsax.shopping_cart;
      case 'users':
        return Iconsax.people;
      default:
        return Iconsax.code;
    }
  }
  
  /// Builds the transcription overlay that shows during voice input
  Widget _buildTranscriptionOverlay() {
    return Positioned(
      bottom: 100,
      left: 0,
      right: 0,
      child: Center(
        child: FadeIn(
          duration: const Duration(milliseconds: 200),
          child: GlassContainer(
            width: 300,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            borderRadius: BorderRadius.circular(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Listening indicator with animated pulse
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Pulsing mic icon
                    Pulse(
                      infinite: true,
                      duration: const Duration(milliseconds: 1500),
                      child: const Icon(
                        Iconsax.microphone,
                        color: AppColors.electricCyan,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Listening...',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.electricCyan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Tap to stop hint
                Text(
                  'Tap the mic button to stop',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the analyzing view - shown while analyzing the prompt
  Widget _buildAnalyzingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Pulsating brain icon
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
          
          const SizedBox(height: 32),
          
          // Analyzing text
          Text(
            'Analyzing your idea...',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: AppColors.electricCyan,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Checking for missing critical axioms',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the clarifying view - Interrogation Loop questions
  Widget _buildClarifyingView(ConversationState state, bool isDesktop) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 80 : 24,
        vertical: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Assistant message
          FadeInLeft(
            duration: const Duration(milliseconds: 500),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Avatar
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.accentGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Iconsax.cpu,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Message bubble
                Expanded(
                  child: GlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Planar AI',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.electricCyan,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.history.isNotEmpty 
                              ? state.history.last.content 
                              : 'Before I architect this, I need to know a few things:',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: AppColors.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Clarification questions as cards
          ...state.questions.asMap().entries.map((entry) {
            final index = entry.key;
            final question = entry.value;
            
            // Only show unanswered questions or the current one
            if (question.isAnswered && index != state.currentQuestionIndex) {
              return const SizedBox.shrink();
            }
            
            return ClarificationCard(
              question: question,
              animationDelay: Duration(milliseconds: 100 * index),
              onOptionSelected: (option) {
                ref.read(architectProvider.notifier).answerQuestion(
                  question.id,
                  option,
                );
              },
            );
          }),
          
          // Show answered questions summary
          if (state.questions.any((q) => q.isAnswered)) ...[
            const SizedBox(height: 24),
            _buildAnsweredSummary(state),
          ],
        ],
      ),
    );
  }

  /// Builds a summary of answered questions
  Widget _buildAnsweredSummary(ConversationState state) {
    final answeredQuestions = state.questions.where((q) => q.isAnswered).toList();
    
    return FadeInUp(
      duration: const Duration(milliseconds: 400),
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Iconsax.tick_circle,
                  color: AppColors.success,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Your Choices',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: answeredQuestions.map((q) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.electricCyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.electricCyan.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${q.category.toUpperCase()}: ${q.selectedOption?.label ?? ""}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.electricCyan,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the Secrets Wizard view
  Widget _buildSecretsWizardView(ConversationState state, bool isDesktop) {
    final currentSecret = state.currentSecret;
    
    if (currentSecret == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 80 : 24,
        vertical: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          FadeInDown(
            duration: const Duration(milliseconds: 500),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: AppColors.accentGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Iconsax.key,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Secrets Wizard',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Step ${state.currentSecretIndex + 1} of ${state.requiredSecrets.length}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Progress indicator
          FadeInDown(
            delay: const Duration(milliseconds: 200),
            duration: const Duration(milliseconds: 500),
            child: LinearProgressIndicator(
              value: (state.currentSecretIndex + 1) / state.requiredSecrets.length,
              backgroundColor: AppColors.glassBorder,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.electricCyan),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Current secret card
          SecretsWizardCard(
            secret: currentSecret,
            onSecretProvided: (value) {
              ref.read(architectProvider.notifier).provideSecret(
                currentSecret.id,
                value,
              );
            },
            onSkip: () {
              ref.read(architectProvider.notifier).skipSecret(currentSecret.id);
            },
          ),
        ],
      ),
    );
  }

  /// Builds the generating view - shown while generating specification
  Widget _buildGeneratingView(ConversationState state) {
    final thinkingMessage = ref.read(architectProvider.notifier).getThinkingMessage();
    
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Pulsating icon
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
                  animatedTexts: [
                    TypewriterAnimatedText(
                      thinkingMessage,
                      speed: const Duration(milliseconds: 50),
                    ),
                  ],
                  repeatForever: false,
                  totalRepeatCount: 1,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Progress bar
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  value: state.progress,
                  backgroundColor: AppColors.glassBorder,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.electricCyan),
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                '${(state.progress * 100).toInt()}%',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the error view
  Widget _buildErrorView(ConversationState state, bool isDesktop) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: isDesktop ? 80 : 24),
        child: GlassContainer(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Error icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Iconsax.warning_2,
                  color: AppColors.error,
                  size: 40,
                ),
              ),
              
              const SizedBox(height: 24),
              
              Text(
                'Something went wrong',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                state.errorMessage ?? 'An unexpected error occurred',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Retry button
              GestureDetector(
                onTap: () {
                  ref.read(architectProvider.notifier).reset();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppColors.shinyButtonGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Try Again',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the animated mic button
  Widget _buildMicButton() {
    return AvatarGlow(
      animate: _isListening,
      glowColor: AppColors.electricCyan,
      glowRadiusFactor: 0.4,
      duration: const Duration(milliseconds: 2000),
      repeat: true,
      child: GestureDetector(
        onTap: _handleMicTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            shape: BoxShape.circle,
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

  /// Builds the glass input field
  Widget _buildGlassInputField(bool isDesktop) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isDesktop ? 600 : double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: _isFocused ? AppColors.cyanGlowSubtle : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.glassFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isFocused 
                    ? AppColors.electricCyan.withOpacity(0.5)
                    : AppColors.glassBorder,
                width: _isFocused ? 1.5 : 1.0,
              ),
            ),
            child: TextField(
              controller: _textController,
              focusNode: _focusNode,
              style: GoogleFonts.inter(
                color: AppColors.textPrimary,
                fontSize: 16,
              ),
              maxLines: 4,
              minLines: 2,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'e.g., "A fitness app with workout tracking and social features"',
                hintStyle: GoogleFonts.inter(
                  color: AppColors.textSecondary.withOpacity(0.5),
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the submit button
  Widget _buildSubmitButton() {
    return MouseRegion(
      onEnter: (_) => _buttonScaleController.forward(),
      onExit: (_) => _buttonScaleController.reverse(),
      child: AnimatedBuilder(
        animation: _buttonScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _buttonScaleAnimation.value,
            child: GestureDetector(
              onTap: _handleSubmit,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.shinyButtonGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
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
                    const Icon(
                      Iconsax.magic_star,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Architect My App',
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

  /// Handles mic button tap
  Future<void> _handleMicTap() async {
    HapticFeedback.mediumImpact();
    
    // If already listening, stop completely
    if (_isListening) {
      await _speechService.stopListening();
      setState(() {
        _isListening = false;
        _showTranscription = false;
      });
      return;
    }

    final isSignedIn = await _ensureSignedIn();
    if (!isSignedIn) {
      return;
    }
    
    // Set UI to listening state immediately for better UX
    setState(() {
      _isListening = true;
      _showTranscription = true;
      _transcribedText = 'Listening...';
    });
    
    // Get existing text to append to
    final existingText = _textController.text.trim();
    
    // Start listening with error handling
    try {
      final success = await _speechService.startListening(
        onResult: (text) {
          // Update the transcribed text
          setState(() {
            if (text.isNotEmpty) {
              _transcribedText = text;
              _textController.text = text.replaceAll('...', '');
              
              // Position cursor at the end
              _textController.selection = TextSelection.fromPosition(
                TextPosition(offset: _textController.text.length),
              );
            }
          });
        },
        onStatusChange: (isListening) {
          setState(() {
            _isListening = isListening;
            
            // If stopped listening and we have text, hide transcription after delay
            if (!isListening && _transcribedText.isNotEmpty && _transcribedText != 'Listening...') {
              Future.delayed(const Duration(milliseconds: 1500), () {
                if (mounted) {
                  setState(() {
                    _showTranscription = false;
                  });
                }
              });
            }
          });
        },
        onError: (error) {
          // Show all errors now that we're using real speech recognition
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error: $error',
                style: GoogleFonts.inter(color: Colors.white),
              ),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        },
        // Pass existing text for appending
        existingText: existingText,
      );
      
      // If failed to start and no transcription has happened, show error
      if (!success && _transcribedText == 'Listening...') {
        setState(() {
          _isListening = false;
          _showTranscription = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please allow microphone access and try again',
              style: GoogleFonts.inter(color: Colors.white),
            ),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      // Handle any unexpected errors
      setState(() {
        _isListening = false;
        _showTranscription = false;
      });
      
      // Show a user-friendly error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Speech recognition error. Please try again.',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  /// Handles submit button tap
  Future<void> _handleSubmit() async {
    final prompt = _textController.text.trim();
    
    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please describe your app idea first',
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
    
    // Check if user has credits before proceeding
    final creditsNotifier = ref.read(creditsProvider.notifier);
    if (!creditsNotifier.canGenerate()) {
      // Show refill modal if out of credits
      showRefillModal(context);
      return;
    }
    
    HapticFeedback.mediumImpact();
    
    // Submit the prompt to the architect provider
    await ref.read(architectProvider.notifier).submitPrompt(prompt);
  }

  Future<bool> _ensureSignedIn() async {
    if (FirebaseAuth.instance.currentUser != null) {
      return true;
    }

    await _showAuthDialog();
    return FirebaseAuth.instance.currentUser != null;
  }

  Future<void> _showAuthDialog() async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String? errorMessage;
    bool isLoading = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            Future<void> handleEmailAuth({required bool isSignUp}) async {
              final email = emailController.text.trim();
              final password = passwordController.text;

              if (!email.contains('@') || password.length < 6) {
                setState(() => errorMessage = 'Enter a valid email and password.');
                return;
              }

              setState(() {
                isLoading = true;
                errorMessage = null;
              });

              try {
                if (isSignUp) {
                  await _authService.signUpWithEmail(email, password);
                } else {
                  await _authService.signInWithEmail(email, password);
                }
              } catch (e) {
                setState(() => errorMessage = _formatAuthError(e));
              } finally {
                if (context.mounted) {
                  setState(() => isLoading = false);
                }
              }

              if (FirebaseAuth.instance.currentUser != null && dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            }

            Future<void> handleGoogleAuth() async {
              setState(() {
                isLoading = true;
                errorMessage = null;
              });

              try {
                await _authService.signInWithGoogle();
              } catch (e) {
                setState(() => errorMessage = _formatAuthError(e));
              } finally {
                if (context.mounted) {
                  setState(() => isLoading = false);
                }
              }

              if (FirebaseAuth.instance.currentUser != null && dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            }

            return AlertDialog(
              backgroundColor: AppColors.deepMidnightBlue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Sign in to continue',
                style: GoogleFonts.inter(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              content: SizedBox(
                width: 360,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildAuthTextField(
                      controller: emailController,
                      hintText: 'Email',
                      isPassword: false,
                    ),
                    const SizedBox(height: 12),
                    _buildAuthTextField(
                      controller: passwordController,
                      hintText: 'Password (min 6 chars)',
                      isPassword: true,
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        errorMessage!,
                        style: GoogleFonts.inter(
                          color: AppColors.error,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 16),
                    _buildAuthActionButton(
                      label: 'Sign in',
                      isPrimary: true,
                      isLoading: isLoading,
                      onPressed: () => handleEmailAuth(isSignUp: false),
                    ),
                    const SizedBox(height: 10),
                    _buildAuthActionButton(
                      label: 'Create account',
                      isPrimary: false,
                      isLoading: isLoading,
                      onPressed: () => handleEmailAuth(isSignUp: true),
                    ),
                    const SizedBox(height: 10),
                    _buildAuthActionButton(
                      label: 'Continue with Google',
                      isPrimary: false,
                      isLoading: isLoading,
                      onPressed: handleGoogleAuth,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.of(dialogContext).pop(),
                  child: Text(
                    'Not now',
                    style: GoogleFonts.inter(color: AppColors.textSecondary),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildAuthTextField({
    required TextEditingController controller,
    required String hintText,
    required bool isPassword,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isPassword ? TextInputType.visiblePassword : TextInputType.emailAddress,
      textInputAction: isPassword ? TextInputAction.done : TextInputAction.next,
      style: GoogleFonts.inter(color: AppColors.textPrimary, fontSize: 14),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.glassFill,
        hintText: hintText,
        hintStyle: GoogleFonts.inter(color: AppColors.textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.electricCyan.withOpacity(0.6)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  Widget _buildAuthActionButton({
    required String label,
    required bool isPrimary,
    required bool isLoading,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? AppColors.electricCyan : AppColors.glassFill,
          foregroundColor: isPrimary ? Colors.black : AppColors.textPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: AppColors.glassBorder),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                label,
                style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
              ),
      ),
    );
  }

  String _formatAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'configuration-not-found':
          return 'Authentication is not enabled for this Firebase project.';
        case 'operation-not-allowed':
          return 'This sign-in method is disabled.';
        case 'email-already-in-use':
          return 'That email is already in use. Try signing in.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'user-not-found':
          return 'No account found for this email.';
        case 'wrong-password':
          return 'Incorrect password. Try again.';
        case 'network-request-failed':
          return 'Network error. Check your connection.';
        default:
          return error.message ?? error.code;
      }
    }

    return error.toString();
  }
}
