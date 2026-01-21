/// Represents the different phases of the Planar AI conversation flow
/// The AI acts as a "Consultative Architect" that interviews the user
enum ConversationPhase {
  /// Initial state - waiting for user's app idea
  idle,
  
  /// Analyzing the user's input for missing critical axioms
  analyzing,
  
  /// Asking clarification questions (Interrogation Loop)
  clarifying,
  
  /// Collecting secrets/API keys (Secrets Wizard)
  collectingSecrets,
  
  /// Generating the final specification
  generating,
  
  /// Successfully generated the specification
  complete,
  
  /// An error occurred during the process
  error,
}

/// Represents a clarification question with selectable options
/// These are rendered as clickable badges in the UI for speed
class ClarificationQuestion {
  /// Unique identifier for this question
  final String id;
  
  /// The question text to display
  final String question;
  
  /// The category of this question (e.g., 'backend', 'styling', 'auth')
  final String category;
  
  /// List of selectable options for this question
  final List<ClarificationOption> options;
  
  /// Whether this question has been answered
  final bool isAnswered;
  
  /// The selected option (if answered)
  final ClarificationOption? selectedOption;

  const ClarificationQuestion({
    required this.id,
    required this.question,
    required this.category,
    required this.options,
    this.isAnswered = false,
    this.selectedOption,
  });

  /// Creates a copy with the given fields replaced
  ClarificationQuestion copyWith({
    String? id,
    String? question,
    String? category,
    List<ClarificationOption>? options,
    bool? isAnswered,
    ClarificationOption? selectedOption,
  }) {
    return ClarificationQuestion(
      id: id ?? this.id,
      question: question ?? this.question,
      category: category ?? this.category,
      options: options ?? this.options,
      isAnswered: isAnswered ?? this.isAnswered,
      selectedOption: selectedOption ?? this.selectedOption,
    );
  }
}

/// Represents a selectable option for a clarification question
/// Now includes "Educated Selection" fields: pros, cons, pricingTier
class ClarificationOption {
  /// Unique identifier for this option
  final String id;
  
  /// Display label for the option
  final String label;
  
  /// Optional icon key (maps to Lucide icon)
  final String? iconKey;
  
  /// The value to use when this option is selected
  final String value;
  
  /// Short description - the "Why" pitch (1 sentence)
  final String? description;
  
  /// List of pros for this option (e.g., "Open Source", "Great DX")
  final List<String> pros;
  
  /// List of cons for this option (e.g., "Self-hosting is hard")
  final List<String> cons;
  
  /// Pricing tier info (e.g., "Free tier available", "Expensive at scale")
  final String? pricingTier;
  
  /// Whether this option requires API keys (triggers Secrets Wizard)
  final bool requiresSecrets;
  
  /// List of required secret keys if requiresSecrets is true
  final List<String> requiredSecretKeys;

  const ClarificationOption({
    required this.id,
    required this.label,
    required this.value,
    this.iconKey,
    this.description,
    this.pros = const [],
    this.cons = const [],
    this.pricingTier,
    this.requiresSecrets = false,
    this.requiredSecretKeys = const [],
  });
}

/// Represents a secret/API key that needs to be collected
class SecretKey {
  /// Unique identifier for this secret
  final String id;
  
  /// Display name for the secret (e.g., "Supabase Anon Key")
  final String name;
  
  /// The environment variable name (e.g., "SUPABASE_ANON_KEY")
  final String envVarName;
  
  /// Instructions on how to obtain this key
  final String instructions;
  
  /// URL to the dashboard where the key can be found
  final String? dashboardUrl;
  
  /// Whether this secret has been provided
  final bool isProvided;
  
  /// The actual value (stored securely, never in rules file)
  final String? value;

  const SecretKey({
    required this.id,
    required this.name,
    required this.envVarName,
    required this.instructions,
    this.dashboardUrl,
    this.isProvided = false,
    this.value,
  });

  /// Creates a copy with the given fields replaced
  SecretKey copyWith({
    String? id,
    String? name,
    String? envVarName,
    String? instructions,
    String? dashboardUrl,
    bool? isProvided,
    String? value,
  }) {
    return SecretKey(
      id: id ?? this.id,
      name: name ?? this.name,
      envVarName: envVarName ?? this.envVarName,
      instructions: instructions ?? this.instructions,
      dashboardUrl: dashboardUrl ?? this.dashboardUrl,
      isProvided: isProvided ?? this.isProvided,
      value: value ?? this.value,
    );
  }
}

/// The finalized architecture configuration after all questions are answered
class ArchitectConfig {
  /// The original user prompt/app idea
  final String originalPrompt;
  
  /// Selected backend provider (e.g., 'supabase', 'firebase', 'none')
  final String? backend;
  
  /// Selected authentication method (e.g., 'email', 'oauth', 'none')
  final String? authMethod;
  
  /// Selected styling library (e.g., 'tailwind', 'css_modules', 'flex_color_scheme')
  final String? stylingLibrary;
  
  /// Selected language (e.g., 'typescript', 'javascript', 'dart')
  final String? language;
  
  /// Selected framework (e.g., 'flutter', 'nextjs', 'react')
  final String? framework;
  
  /// Selected state management (e.g., 'riverpod', 'bloc', 'zustand')
  final String? stateManagement;
  
  /// Whether this is a premium template (requires Pro tier)
  final bool isPremiumTemplate;
  
  /// Template type if premium (e.g., 'saas_boilerplate', 'ai_agent_swarm')
  final String? premiumTemplateType;
  
  /// All collected secrets (keys stored securely)
  final List<SecretKey> secrets;
  
  /// Additional custom configurations from the conversation
  final Map<String, String> customConfig;

  const ArchitectConfig({
    required this.originalPrompt,
    this.backend,
    this.authMethod,
    this.stylingLibrary,
    this.language,
    this.framework,
    this.stateManagement,
    this.isPremiumTemplate = false,
    this.premiumTemplateType,
    this.secrets = const [],
    this.customConfig = const {},
  });

  /// Creates a copy with the given fields replaced
  ArchitectConfig copyWith({
    String? originalPrompt,
    String? backend,
    String? authMethod,
    String? stylingLibrary,
    String? language,
    String? framework,
    String? stateManagement,
    bool? isPremiumTemplate,
    String? premiumTemplateType,
    List<SecretKey>? secrets,
    Map<String, String>? customConfig,
  }) {
    return ArchitectConfig(
      originalPrompt: originalPrompt ?? this.originalPrompt,
      backend: backend ?? this.backend,
      authMethod: authMethod ?? this.authMethod,
      stylingLibrary: stylingLibrary ?? this.stylingLibrary,
      language: language ?? this.language,
      framework: framework ?? this.framework,
      stateManagement: stateManagement ?? this.stateManagement,
      isPremiumTemplate: isPremiumTemplate ?? this.isPremiumTemplate,
      premiumTemplateType: premiumTemplateType ?? this.premiumTemplateType,
      secrets: secrets ?? this.secrets,
      customConfig: customConfig ?? this.customConfig,
    );
  }

  /// Checks if all critical axioms are defined
  bool get isComplete {
    return backend != null &&
        stylingLibrary != null &&
        framework != null &&
        stateManagement != null;
  }

  /// Returns a list of missing critical axioms
  List<String> get missingAxioms {
    final missing = <String>[];
    if (backend == null) missing.add('backend');
    if (stylingLibrary == null) missing.add('styling');
    if (framework == null) missing.add('framework');
    if (stateManagement == null) missing.add('state_management');
    return missing;
  }
}

/// The complete conversation state for the Planar AI Architect
class ConversationState {
  /// Current phase of the conversation
  final ConversationPhase phase;
  
  /// The user's original app idea prompt
  final String prompt;
  
  /// List of clarification questions to ask
  final List<ClarificationQuestion> questions;
  
  /// Current question index (for step-by-step flow)
  final int currentQuestionIndex;
  
  /// List of secrets that need to be collected
  final List<SecretKey> requiredSecrets;
  
  /// Current secret index (for step-by-step Secrets Wizard)
  final int currentSecretIndex;
  
  /// The finalized architecture configuration
  final ArchitectConfig? config;
  
  /// The generated specification (final output)
  final String? specification;
  
  /// Error message if something went wrong
  final String? errorMessage;
  
  /// Progress indicator (0.0 to 1.0) for the generating phase
  final double progress;
  
  /// Conversation history for multi-turn context
  final List<ConversationMessage> history;

  const ConversationState({
    required this.phase,
    required this.prompt,
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.requiredSecrets = const [],
    this.currentSecretIndex = 0,
    this.config,
    this.specification,
    this.errorMessage,
    this.progress = 0.0,
    this.history = const [],
  });

  /// Creates the initial state
  factory ConversationState.initial() {
    return const ConversationState(
      phase: ConversationPhase.idle,
      prompt: '',
    );
  }

  /// Creates a copy with the given fields replaced
  ConversationState copyWith({
    ConversationPhase? phase,
    String? prompt,
    List<ClarificationQuestion>? questions,
    int? currentQuestionIndex,
    List<SecretKey>? requiredSecrets,
    int? currentSecretIndex,
    ArchitectConfig? config,
    String? specification,
    String? errorMessage,
    double? progress,
    List<ConversationMessage>? history,
  }) {
    return ConversationState(
      phase: phase ?? this.phase,
      prompt: prompt ?? this.prompt,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      requiredSecrets: requiredSecrets ?? this.requiredSecrets,
      currentSecretIndex: currentSecretIndex ?? this.currentSecretIndex,
      config: config ?? this.config,
      specification: specification ?? this.specification,
      errorMessage: errorMessage ?? this.errorMessage,
      progress: progress ?? this.progress,
      history: history ?? this.history,
    );
  }

  /// Gets the current clarification question (if in clarifying phase)
  ClarificationQuestion? get currentQuestion {
    if (questions.isEmpty || currentQuestionIndex >= questions.length) {
      return null;
    }
    return questions[currentQuestionIndex];
  }

  /// Gets the current secret to collect (if in collectingSecrets phase)
  SecretKey? get currentSecret {
    if (requiredSecrets.isEmpty || currentSecretIndex >= requiredSecrets.length) {
      return null;
    }
    return requiredSecrets[currentSecretIndex];
  }

  /// Checks if all questions have been answered
  bool get allQuestionsAnswered {
    return questions.every((q) => q.isAnswered);
  }

  /// Checks if all secrets have been provided
  bool get allSecretsProvided {
    return requiredSecrets.every((s) => s.isProvided);
  }
}

/// Represents a message in the conversation history
class ConversationMessage {
  /// Role of the message sender ('user' or 'assistant')
  final String role;
  
  /// The message content
  final String content;
  
  /// Timestamp of the message
  final DateTime timestamp;
  
  /// Optional structured data (for clarification responses)
  final Map<String, dynamic>? metadata;

  const ConversationMessage({
    required this.role,
    required this.content,
    required this.timestamp,
    this.metadata,
  });
}
