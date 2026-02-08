import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service for OpenAI API access via Firebase Function proxy
/// 
/// SECURITY: API key is stored securely in Firebase Secret Manager
/// All requests are proxied through Firebase Functions to avoid CORS issues
/// and keep the API key secure
class DirectOpenAIService {
  // Firebase Functions base URL - uses environment variable
  static const String _functionsBaseUrl = String.fromEnvironment(
    'FUNCTIONS_BASE_URL',
    defaultValue: 'https://us-central1-sigil-a5a2d.cloudfunctions.net',
  );

  /// Call the OpenAI Chat Completions API via Firebase Function proxy
  static Future<Map<String, dynamic>> callChatCompletions({
    required String model,
    required List<Map<String, String>> messages,
    int maxTokens = 1000,
    double temperature = 0.7,
  }) async {
    try {
      print('DirectOpenAIService: Calling OpenAI API via proxy with model: $model');
      
      // Prepare request body for the proxy
      final requestBody = jsonEncode({
        'model': model,
        'messages': messages,
        'max_tokens': maxTokens,
        'temperature': temperature,
      });
      
      // Make API call through Firebase Function proxy
      final response = await http.post(
        Uri.parse('$_functionsBaseUrl/proxyOpenAI'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: requestBody,
      );
      
      print('DirectOpenAIService: Response status code: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'data': data,
        };
      } else {
        print('DirectOpenAIService: Error response: ${response.body}');
        return {
          'success': false,
          'error': 'API error: ${response.statusCode}',
          'message': response.body,
        };
      }
    } catch (e) {
      print('DirectOpenAIService: Exception: $e');
      return {
        'success': false,
        'error': 'Exception',
        'message': e.toString(),
      };
    }
  }
  
  /// Test the API connection
  static Future<bool> testConnection() async {
    try {
      // Use a very small request to test connection
      final result = await callChatCompletions(
        model: 'gpt-4o-mini',
        messages: [
          {'role': 'user', 'content': 'Hi'}
        ],
        maxTokens: 1,
      );
      
      print('DirectOpenAIService: Test connection result: ${result['success']}');
      if (result['success'] != true) {
        print('DirectOpenAIService: Error message: ${result['message']}');
      }
      
      return result['success'] == true;
    } catch (e) {
      print('DirectOpenAIService: Test connection failed with exception: $e');
      return false;
    }
  }
}
