/// Service to interact with Anthropic's Claude API
class AnthropicService {
  // Fixed API key - always use this key for all requests
  static const String _apiKey = '***REMOVED***';
  
  /// Get the API key - always returns the fixed key
  String getApiKey() {
    return _apiKey;
  }
  
  /// Check if API key is set - always true since we use a fixed key
  Future<bool> isApiKeySet() async {
    return true;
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
