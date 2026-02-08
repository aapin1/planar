import 'dart:convert';
import 'package:http/http.dart' as http;

/// A simple service to test API connections directly
class SimpleApiTest {
  /// Test the OpenAI API directly with a provided key
  static Future<Map<String, dynamic>> testOpenAI(String apiKey) async {
    try {
      print('SimpleApiTest: Testing OpenAI API with provided key');
      print('SimpleApiTest: Key length: ${apiKey.length}');
      print('SimpleApiTest: Key starts with: ${apiKey.substring(0, 5)}...');
      
      final response = await http.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {'role': 'user', 'content': 'Hello'}
          ],
          'max_tokens': 5,
        }),
      );
      
      print('SimpleApiTest: Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': 'API connection successful',
          'data': jsonDecode(response.body),
        };
      } else {
        print('SimpleApiTest: Error body: ${response.body}');
        return {
          'success': false,
          'message': 'API error: ${response.statusCode}',
          'error': response.body,
        };
      }
    } catch (e) {
      print('SimpleApiTest: Exception: $e');
      return {
        'success': false,
        'message': 'Exception: $e',
      };
    }
  }
  
  /// Test the Firebase Function that provides the OpenAI API key
  static Future<Map<String, dynamic>> testGetOpenAIKey() async {
    try {
      print('SimpleApiTest: Testing getOpenAIKey function');
      
      // Try both URLs
      final urls = [
        'https://getopenaikey-xqkvpila7a-uc.a.run.app',
        'https://us-central1-sigil-a5a2d.cloudfunctions.net/getOpenAIKey'
      ];
      
      for (final url in urls) {
        print('SimpleApiTest: Trying URL: $url');
        
        final response = await http.get(Uri.parse(url));
        print('SimpleApiTest: Response status: ${response.statusCode}');
        
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final key = data['key'] as String? ?? '';
          
          print('SimpleApiTest: Key received, length: ${key.length}');
          if (key.isNotEmpty) {
            print('SimpleApiTest: Key starts with: ${key.substring(0, 5)}...');
            
            // Test the key with OpenAI
            final testResult = await testOpenAI(key);
            return {
              'success': testResult['success'],
              'message': 'Key retrieved from $url: ${testResult['message']}',
              'data': testResult['data'],
            };
          } else {
            print('SimpleApiTest: Empty key received');
            return {
              'success': false,
              'message': 'Empty key received from $url',
            };
          }
        }
      }
      
      return {
        'success': false,
        'message': 'Failed to retrieve key from all URLs',
      };
    } catch (e) {
      print('SimpleApiTest: Exception: $e');
      return {
        'success': false,
        'message': 'Exception: $e',
      };
    }
  }
}
