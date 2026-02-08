import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/features/home/domain/conversation_state.dart';
import 'package:spec_architect/features/credits/domain/credits_provider.dart';
import 'package:spec_architect/services/sigil_architect_service.dart';

// This will generate the provider code
part 'architect_provider.g.dart';

/// Provider that manages the Planar AI Architect conversation flow
/// Handles the "Interrogation Loop" and "Secrets Wizard" features
@riverpod
class Architect extends _$Architect {
  // Timer for updating the progress during generation phase
  Timer? _progressTimer;
  
  // The Planar AI Architect service instance
  late final SigilArchitectService _architectService;
  
  @override
  ConversationState build() {
    // Initialize the architect service
    _architectService = SigilArchitectService();
    
    // Clean up the timer when the provider is disposed
    ref.onDispose(() {
      _progressTimer?.cancel();
    });
    
    // Return the initial state
    return ConversationState.initial();
  }
  
  /// Starts the conversation with the user's app idea
  /// This triggers the "Interrogation Loop" - analyzing for missing axioms
  Future<void> submitPrompt(String prompt) async {
    // Validate the prompt is not empty
    if (prompt.trim().isEmpty) {
      state = state.copyWith(
        phase: ConversationPhase.error,
        errorMessage: 'Please enter an app idea',
      );
      return;
    }
    
    // Update state to analyzing phase
    state = state.copyWith(
      phase: ConversationPhase.analyzing,
      prompt: prompt,
      history: [
        ...state.history,
        ConversationMessage(
          role: 'user',
          content: prompt,
          timestamp: DateTime.now(),
        ),
      ],
    );
    
    try {
      // Analyze the prompt using the AI service
      print('Provider: Calling analyzePrompt...');
      final analysisResult = await _architectService.analyzePrompt(prompt);
      print('Provider: Got result - needsClarification: ${analysisResult.needsClarification}, hasSpec: ${analysisResult.generatedSpec != null}');
      
      // Check if we need clarification (missing axioms)
      if (analysisResult.needsClarification) {
        // Check if there are actual questions to ask
        if (analysisResult.questions.isEmpty) {
          // No questions but needs clarification = error state
          state = state.copyWith(
            phase: ConversationPhase.error,
            errorMessage: analysisResult.clarificationMessage.isNotEmpty 
                ? analysisResult.clarificationMessage 
                : 'Unable to process request. Please try again.',
          );
        } else {
          // Transition to clarifying phase with questions
          state = state.copyWith(
            phase: ConversationPhase.clarifying,
            questions: analysisResult.questions,
            currentQuestionIndex: 0,
            config: ArchitectConfig(originalPrompt: prompt),
            history: [
              ...state.history,
              ConversationMessage(
                role: 'assistant',
                content: analysisResult.clarificationMessage,
                timestamp: DateTime.now(),
                metadata: {'type': 'clarification_request'},
              ),
            ],
          );
        }
      } else {
        // Claude returned ready state with full specification
        if (analysisResult.generatedSpec != null) {
          // Deduct one credit for successful generation
          await ref.read(creditsProvider.notifier).useCredit();
          await _markHasGeneratedSpec();
          
          // Specification already generated - go directly to complete
          state = state.copyWith(
            phase: ConversationPhase.complete,
            specification: analysisResult.generatedSpec,
            config: analysisResult.config,
            progress: 1.0,
            history: [
              ...state.history,
              ConversationMessage(
                role: 'assistant',
                content: analysisResult.clarificationMessage.isNotEmpty 
                    ? analysisResult.clarificationMessage 
                    : 'Your architecture blueprint is ready!',
                timestamp: DateTime.now(),
                metadata: {'type': 'generation_complete'},
              ),
            ],
          );
        } else {
          // No spec but ready - check for secrets then generate
          await _checkSecretsAndGenerate(analysisResult.config!);
        }
      }
    } catch (e) {
      state = state.copyWith(
        phase: ConversationPhase.error,
        errorMessage: 'Failed to analyze prompt: ${e.toString()}',
      );
    }
  }
  
  /// Handles the user's answer to a clarification question
  /// Updates the config and moves to the next question or phase
  Future<void> answerQuestion(String questionId, ClarificationOption option) async {
    // Find the question and update it as answered
    final updatedQuestions = state.questions.map((q) {
      if (q.id == questionId) {
        return q.copyWith(
          isAnswered: true,
          selectedOption: option,
        );
      }
      return q;
    }).toList();
    
    // Update the config with the selected option
    final updatedConfig = _updateConfigWithAnswer(
      state.config!,
      state.questions.firstWhere((q) => q.id == questionId).category,
      option,
    );
    
    // Check if this option requires secrets
    List<SecretKey> newSecrets = [...state.requiredSecrets];
    if (option.requiresSecrets) {
      // Add required secrets for this option
      newSecrets.addAll(_getSecretsForOption(option));
    }
    
    // UX CLEANUP: Do NOT add selection to chat history (no echo)
    // The selection is shown via the highlighted card + "Your Choices" summary
    // This keeps the chat window clean for conversation only
    
    // Check if all questions are answered
    final allAnswered = updatedQuestions.every((q) => q.isAnswered);
    
    if (allAnswered) {
      // All questions answered - call Claude again with the updated config
      state = state.copyWith(
        phase: ConversationPhase.analyzing,
        questions: updatedQuestions,
        config: updatedConfig,
        requiredSecrets: newSecrets,
      );
      
      // Build config map from answered questions
      final configMap = <String, String>{};
      for (final q in updatedQuestions) {
        if (q.selectedOption != null) {
          configMap[q.category] = q.selectedOption!.value;
        }
      }
      
      // Call Claude again with the updated config
      try {
        final result = await _architectService.analyzePrompt(
          state.config!.originalPrompt,
          existingConfig: configMap,
        );
        
        if (result.needsClarification && result.questions.isNotEmpty) {
          // More questions needed
          state = state.copyWith(
            phase: ConversationPhase.clarifying,
            questions: result.questions,
            currentQuestionIndex: 0,
            history: [
              ...state.history,
              ConversationMessage(
                role: 'assistant',
                content: result.clarificationMessage,
                timestamp: DateTime.now(),
                metadata: {'type': 'clarification_request'},
              ),
            ],
          );
        } else if (result.generatedSpec != null) {
          // Deduct one credit for successful generation
          await ref.read(creditsProvider.notifier).useCredit();
          await _markHasGeneratedSpec();
          
          // Specification ready
          state = state.copyWith(
            phase: ConversationPhase.complete,
            specification: result.generatedSpec,
            config: result.config ?? updatedConfig,
            progress: 1.0,
            history: [
              ...state.history,
              ConversationMessage(
                role: 'assistant',
                content: result.clarificationMessage.isNotEmpty 
                    ? result.clarificationMessage 
                    : 'Your architecture blueprint is ready!',
                timestamp: DateTime.now(),
                metadata: {'type': 'generation_complete'},
              ),
            ],
          );
        } else {
          // Fallback to secrets check
          await _checkSecretsAndGenerate(updatedConfig);
        }
      } catch (e) {
        state = state.copyWith(
          phase: ConversationPhase.error,
          errorMessage: 'Failed to generate: ${e.toString()}',
        );
      }
    } else {
      // Move to the next unanswered question
      final nextIndex = updatedQuestions.indexWhere((q) => !q.isAnswered);
      state = state.copyWith(
        questions: updatedQuestions,
        currentQuestionIndex: nextIndex,
        config: updatedConfig,
        requiredSecrets: newSecrets,
        // history unchanged - no echo
      );
    }
  }
  
  /// Handles the user providing a secret/API key
  Future<void> provideSecret(String secretId, String value) async {
    // Update the secret as provided
    final updatedSecrets = state.requiredSecrets.map((s) {
      if (s.id == secretId) {
        return s.copyWith(
          isProvided: true,
          value: value,
        );
      }
      return s;
    }).toList();
    
    // Check if all secrets are provided
    final allProvided = updatedSecrets.every((s) => s.isProvided);
    
    if (allProvided) {
      // All secrets provided - proceed to generation
      state = state.copyWith(
        requiredSecrets: updatedSecrets,
        config: state.config!.copyWith(secrets: updatedSecrets),
      );
      await _generateSpecification();
    } else {
      // Move to the next secret
      final nextIndex = updatedSecrets.indexWhere((s) => !s.isProvided);
      state = state.copyWith(
        requiredSecrets: updatedSecrets,
        currentSecretIndex: nextIndex,
      );
    }
  }
  
  /// Skips the current secret (user doesn't want to provide it now)
  Future<void> skipSecret(String secretId) async {
    // Mark the secret as skipped (isProvided = true but value = null)
    final updatedSecrets = state.requiredSecrets.map((s) {
      if (s.id == secretId) {
        return s.copyWith(isProvided: true);
      }
      return s;
    }).toList();
    
    // Check if all secrets are handled
    final allHandled = updatedSecrets.every((s) => s.isProvided);
    
    if (allHandled) {
      // All secrets handled - proceed to generation
      state = state.copyWith(
        requiredSecrets: updatedSecrets,
        config: state.config!.copyWith(secrets: updatedSecrets),
      );
      await _generateSpecification();
    } else {
      // Move to the next secret
      final nextIndex = updatedSecrets.indexWhere((s) => !s.isProvided);
      state = state.copyWith(
        requiredSecrets: updatedSecrets,
        currentSecretIndex: nextIndex,
      );
    }
  }
  
  /// Checks if secrets are needed and transitions to appropriate phase
  Future<void> _checkSecretsAndGenerate(ArchitectConfig config) async {
    if (state.requiredSecrets.isNotEmpty) {
      // Secrets are required - transition to Secrets Wizard
      state = state.copyWith(
        phase: ConversationPhase.collectingSecrets,
        currentSecretIndex: 0,
        config: config,
        history: [
          ...state.history,
          ConversationMessage(
            role: 'assistant',
            content: 'Great choices! Now let\'s set up your API keys so your project is execution-ready.',
            timestamp: DateTime.now(),
            metadata: {'type': 'secrets_wizard_start'},
          ),
        ],
      );
    } else {
      // No secrets needed - proceed directly to generation
      state = state.copyWith(config: config);
      await _generateSpecification();
    }
  }
  
  /// Generates the final specification using the finalized config
  Future<void> _generateSpecification() async {
    // Transition to generating phase
    state = state.copyWith(
      phase: ConversationPhase.generating,
      progress: 0.0,
    );
    
    // Start the progress timer
    _startProgressTimer();
    
    try {
      // Generate the specification using the architect service
      final specification = await _architectService.generateSpecification(
        state.config!,
      );
      
      // Cancel the progress timer
      _progressTimer?.cancel();
      
      // Deduct one credit for successful generation
      await ref.read(creditsProvider.notifier).useCredit();
      await _markHasGeneratedSpec();
      
      // Transition to complete phase
      state = state.copyWith(
        phase: ConversationPhase.complete,
        specification: specification,
        progress: 1.0,
        history: [
          ...state.history,
          ConversationMessage(
            role: 'assistant',
            content: 'Your architecture blueprint is ready!',
            timestamp: DateTime.now(),
            metadata: {'type': 'generation_complete'},
          ),
        ],
      );
    } catch (e) {
      // Cancel the progress timer
      _progressTimer?.cancel();
      
      state = state.copyWith(
        phase: ConversationPhase.error,
        errorMessage: 'Failed to generate specification: ${e.toString()}',
        progress: 0.0,
      );
    }
  }
  
  /// Updates the config with the user's answer to a clarification question
  ArchitectConfig _updateConfigWithAnswer(
    ArchitectConfig config,
    String category,
    ClarificationOption option,
  ) {
    switch (category) {
      case 'backend':
        return config.copyWith(backend: option.value);
      case 'auth':
        return config.copyWith(authMethod: option.value);
      case 'styling':
        return config.copyWith(stylingLibrary: option.value);
      case 'language':
        return config.copyWith(language: option.value);
      case 'framework':
        return config.copyWith(framework: option.value);
      case 'state_management':
        return config.copyWith(stateManagement: option.value);
      default:
        // Store in custom config for unknown categories
        final customConfig = Map<String, String>.from(config.customConfig);
        customConfig[category] = option.value;
        return config.copyWith(customConfig: customConfig);
    }
  }
  
  /// Gets the required secrets for a selected option
  List<SecretKey> _getSecretsForOption(ClarificationOption option) {
    // Map of known secrets for different services
    final secretsMap = {
      'supabase': [
        const SecretKey(
          id: 'supabase_url',
          name: 'Supabase Project URL',
          envVarName: 'SUPABASE_URL',
          instructions: 'Go to your Supabase Dashboard > Settings > API. Copy the "Project URL".',
          dashboardUrl: 'https://supabase.com/dashboard/project/_/settings/api',
        ),
        const SecretKey(
          id: 'supabase_anon_key',
          name: 'Supabase Anon Key',
          envVarName: 'SUPABASE_ANON_KEY',
          instructions: 'Go to your Supabase Dashboard > Settings > API. Copy the "anon public" key.',
          dashboardUrl: 'https://supabase.com/dashboard/project/_/settings/api',
        ),
      ],
      'firebase': [
        const SecretKey(
          id: 'firebase_api_key',
          name: 'Firebase API Key',
          envVarName: 'FIREBASE_API_KEY',
          instructions: 'Go to Firebase Console > Project Settings > General. Copy the "Web API Key".',
          dashboardUrl: 'https://console.firebase.google.com/',
        ),
        const SecretKey(
          id: 'firebase_project_id',
          name: 'Firebase Project ID',
          envVarName: 'FIREBASE_PROJECT_ID',
          instructions: 'Go to Firebase Console > Project Settings > General. Copy the "Project ID".',
          dashboardUrl: 'https://console.firebase.google.com/',
        ),
      ],
      'stripe': [
        const SecretKey(
          id: 'stripe_publishable_key',
          name: 'Stripe Publishable Key',
          envVarName: 'STRIPE_PUBLISHABLE_KEY',
          instructions: 'Go to Stripe Dashboard > Developers > API Keys. Copy the "Publishable key".',
          dashboardUrl: 'https://dashboard.stripe.com/apikeys',
        ),
        const SecretKey(
          id: 'stripe_secret_key',
          name: 'Stripe Secret Key',
          envVarName: 'STRIPE_SECRET_KEY',
          instructions: 'Go to Stripe Dashboard > Developers > API Keys. Copy the "Secret key". Keep this secure!',
          dashboardUrl: 'https://dashboard.stripe.com/apikeys',
        ),
      ],
      'openai': [
        const SecretKey(
          id: 'openai_api_key',
          name: 'OpenAI API Key',
          envVarName: 'OPENAI_API_KEY',
          instructions: 'Go to OpenAI Platform > API Keys. Create a new secret key and copy it.',
          dashboardUrl: 'https://platform.openai.com/api-keys',
        ),
      ],
    };
    
    // Return secrets for the option's required keys
    final secrets = <SecretKey>[];
    for (final key in option.requiredSecretKeys) {
      if (secretsMap.containsKey(key)) {
        secrets.addAll(secretsMap[key]!);
      }
    }
    return secrets;
  }
  
  /// Starts a timer to update the progress during generation
  void _startProgressTimer() {
    _progressTimer?.cancel();
    
    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      final newProgress = state.progress + 0.02;
      
      if (newProgress < 0.9) {
        state = state.copyWith(progress: newProgress);
      } else {
        state = state.copyWith(progress: 0.9);
        timer.cancel();
      }
    });
  }
  
  /// Resets the conversation to initial state
  void reset() {
    _progressTimer?.cancel();
    state = ConversationState.initial();
  }

  Future<void> _markHasGeneratedSpec() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.hasGeneratedSpecKey, true);
    } catch (e) {
      // Non-blocking: failure to persist shouldn't block generation.
      print('Failed to persist generated spec flag: $e');
    }
  }
  
  /// Gets the current thinking message based on progress
  String getThinkingMessage() {
    return _architectService.getThinkingMessage(state.progress);
  }
}
