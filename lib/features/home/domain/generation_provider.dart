import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:spec_architect/features/home/domain/generation_state.dart';
import 'package:spec_architect/services/anthropic_service.dart';

// This will generate the provider code
part 'generation_provider.g.dart';

/// Provider that manages the generation state and process
@riverpod
class Generation extends _$Generation {
  // Timer for updating the progress during loading state
  Timer? _progressTimer;
  
  // Anthropic Claude API service instance
  late final AnthropicService _aiService;
  
  @override
  GenerationState build() {
    // Initialize the AI service
    _aiService = AnthropicService();
    
    // Clean up the timer when the provider is disposed
    ref.onDispose(() {
      _progressTimer?.cancel();
    });
    
    // Return the initial state
    return GenerationState.initial();
  }
  
  /// Updates the prompt in the state
  void updatePrompt(String prompt) {
    state = state.copyWith(prompt: prompt);
  }
  
  /// Starts the generation process
  Future<void> generateSpecification() async {
    // Validate the prompt
    if (state.prompt.trim().isEmpty) {
      state = state.copyWith(
        status: GenerationStatus.error,
        errorMessage: 'Please enter an app idea',
      );
      return;
    }
    
    // Update the state to loading
    state = state.copyWith(
      status: GenerationStatus.loading,
      progress: 0.0,
    );
    
    // Start the progress timer to simulate progress
    _startProgressTimer();
    
    try {
      // Check if API key is set
      final isApiKeySet = await _aiService.isApiKeySet();
      
      if (!isApiKeySet) {
        // Cancel the progress timer
        _progressTimer?.cancel();
        
        // Update the state with the error
        state = state.copyWith(
          status: GenerationStatus.error,
          errorMessage: 'API key not set. Please set your Anthropic API key in settings.',
          progress: 0.0,
        );
        return;
      }
      
      // Call the AI service to generate the specification
      final specification = await _aiService.generateSpecification(state.prompt);
      
      // Cancel the progress timer
      _progressTimer?.cancel();
      
      // Update the state with the generated specification
      state = state.copyWith(
        status: GenerationStatus.success,
        specification: specification,
        progress: 1.0,
      );
    } catch (e) {
      // Cancel the progress timer
      _progressTimer?.cancel();
      
      // Update the state with the error
      state = state.copyWith(
        status: GenerationStatus.error,
        errorMessage: 'Failed to generate specification: ${e.toString()}',
        progress: 0.0,
      );
    }
  }
  
  /// Resets the state to initial
  void reset() {
    // Cancel the progress timer
    _progressTimer?.cancel();
    
    // Reset the state
    state = GenerationState.initial();
  }
  
  /// Starts a timer to update the progress during loading state
  void _startProgressTimer() {
    // Cancel any existing timer
    _progressTimer?.cancel();
    
    // Create a new timer that fires every 100ms
    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      // Calculate the new progress
      // We want to reach about 90% in 3 seconds (the time it takes for the mock service to respond)
      // The remaining 10% will be filled when we get the actual response
      final newProgress = state.progress + 0.03;
      
      // Update the state with the new progress, capped at 0.9
      if (newProgress < 0.9) {
        state = state.copyWith(progress: newProgress);
      } else {
        // Cap at 0.9 and cancel the timer
        state = state.copyWith(progress: 0.9);
        timer.cancel();
      }
    });
  }
  
  /// Gets the current thinking message based on the progress
  String getThinkingMessage() {
    return _aiService.getThinkingMessage(state.progress);
  }
}
