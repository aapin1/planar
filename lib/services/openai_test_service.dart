import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_key_service.dart';

/// Service for testing OpenAI API connections
class OpenAITestService {
  // OpenAI API URL
  static const String _baseUrl = 'https://api.openai.com/v1';
  
  /// Test the OpenAI API connection with a simple request
  static Future<Map<String, dynamic>> testConnection() async {
    try {
      print('OpenAITestService: Starting API connection test');
      
      // Get the API key
      print('OpenAITestService: Retrieving API key');
      final apiKey = await ApiKeyService.getOpenAIKey();
      print('OpenAITestService: API key retrieved, length: ${apiKey.length}');
      
      // Create a simple test request
      print('OpenAITestService: Creating test request');
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {'role': 'user', 'content': 'Say hello'}
          ],
          'max_tokens': 10,
        }),
      );
      
      print('OpenAITestService: Response status code: ${response.statusCode}');
      print('OpenAITestService: Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': 'API connection successful',
          'data': data,
        };
      } else {
        return {
          'success': false,
          'message': 'API error: ${response.statusCode}',
          'error': response.body,
        };
      }
    } catch (e) {
      print('OpenAITestService: Error testing connection: $e');
      return {
        'success': false,
        'message': 'Exception: $e',
      };
    }
  }
  
  /// Test the API key format
  static bool isValidApiKeyFormat(String apiKey) {
    // Check if the key starts with the expected prefix
    if (!apiKey.startsWith('sk-')) {
      print('OpenAITestService: API key does not start with sk-');
      return false;
    }
    
    // Check if the key has a reasonable length
    if (apiKey.length < 30) {
      print('OpenAITestService: API key is too short');
      return false;
    }
    
    return true;
  }
}
