/// Represents the different states of the generation process
enum GenerationStatus {
  /// Initial state, waiting for user input
  initial,
  
  /// Processing the user input, generating specification
  loading,
  
  /// Successfully generated the specification
  success,
  
  /// Failed to generate the specification
  error,
}

/// Represents the state of the generation process
class GenerationState {
  /// The current status of the generation process
  final GenerationStatus status;
  
  /// The user's input prompt (app idea)
  final String prompt;
  
  /// The generated specification markdown
  final String? specification;
  
  /// The error message if the generation failed
  final String? errorMessage;
  
  /// The progress of the generation process (0.0 to 1.0)
  final double progress;
  
  /// Creates a new [GenerationState] instance
  const GenerationState({
    required this.status,
    required this.prompt,
    this.specification,
    this.errorMessage,
    this.progress = 0.0,
  });
  
  /// Creates the initial state
  factory GenerationState.initial() {
    return const GenerationState(
      status: GenerationStatus.initial,
      prompt: '',
    );
  }
  
  /// Creates a copy of this state with the given fields replaced with new values
  GenerationState copyWith({
    GenerationStatus? status,
    String? prompt,
    String? specification,
    String? errorMessage,
    double? progress,
  }) {
    return GenerationState(
      status: status ?? this.status,
      prompt: prompt ?? this.prompt,
      specification: specification ?? this.specification,
      errorMessage: errorMessage ?? this.errorMessage,
      progress: progress ?? this.progress,
    );
  }
}
