/// Service to interact with Anthropic's Claude API
class AnthropicService {
  // API key should be loaded from environment variables or secure storage
  // This is a placeholder - actual key should be loaded securely at runtime
  static String _apiKey = '';
  
  /// Get the API key - should be loaded from secure storage
  String getApiKey() {
    // TODO: Implement secure API key loading
    return _apiKey;
  }
  
  /// Check if API key is set
  Future<bool> isApiKeySet() async {
    // TODO: Implement proper API key validation
    return _apiKey.isNotEmpty;
  }
  
  /// Get the current thinking message based on the progress
  /// 
  /// This is used during the loading state to show a message
  /// [progress] is a value between 0.0 and 1.0 indicating the progress
  String getThinkingMessage(double progress) {
    // List of thinking messages
    const messages = [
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
    
    // Calculate the index based on progress
    final index = (progress * (messages.length - 1)).round();
    
    // Return the message at the calculated index
    return messages[index];
  }
}
