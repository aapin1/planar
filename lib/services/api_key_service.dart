import 'dart:convert';
import 'package:http/http.dart' as http;

/// Service for securely retrieving API keys from Firebase Functions
class ApiKeyService {
  // Firebase Functions URLs
  static const String _openAIKeyUrl = 'https://getopenaikey-xqkvpila7a-uc.a.run.app';
  static const String _functionsBaseUrl = 'https://us-central1-sigil-a5a2d.cloudfunctions.net';
  
  // Cache for API keys
  static final Map<String, String> _keyCache = {};
  
  /// Get the OpenAI API key from Firebase Functions
  static Future<String> getOpenAIKey() async {
    return _getKey('openai', 'getOpenAIKey');
  }
  
  /// Get an API key from Firebase Functions
  /// 
  /// [keyType] is used for caching
  /// [functionName] is the Firebase Function to call
  static Future<String> _getKey(String keyType, String functionName) async {
    print('ApiKeyService: Getting $keyType key from $functionName');
    
    // Check cache first
    if (_keyCache.containsKey(keyType) && _keyCache[keyType]!.isNotEmpty) {
      print('ApiKeyService: Returning cached $keyType key');
      return _keyCache[keyType]!;
    }
    
    try {
      // Call Firebase Function to get the API key
      final Uri uri;
      if (functionName == 'getOpenAIKey') {
        uri = Uri.parse(_openAIKeyUrl);
        print('ApiKeyService: Using direct URL: $_openAIKeyUrl');
      } else {
        uri = Uri.parse('$_functionsBaseUrl/$functionName');
        print('ApiKeyService: Using base URL: $uri');
      }
      
      print('ApiKeyService: Sending request to $uri');
      final response = await http.get(uri);
      print('ApiKeyService: Response status code: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        print('ApiKeyService: Response body length: ${response.body.length}');
        final data = jsonDecode(response.body);
        print('ApiKeyService: Parsed JSON data: $data');
        
        final key = data['key'] as String? ?? '';
        print('ApiKeyService: Key retrieved, length: ${key.length}');
        
        // Cache the key
        if (key.isNotEmpty) {
          _keyCache[keyType] = key;
          print('ApiKeyService: Key cached successfully');
        } else {
          print('ApiKeyService: WARNING - Empty key received');
        }
        
        return key;
      } else {
        print('ApiKeyService: ERROR - Bad status code: ${response.statusCode}');
        print('ApiKeyService: Response body: ${response.body}');
        throw Exception('Failed to get API key: ${response.statusCode}');
      }
    } catch (e) {
      print('ApiKeyService: ERROR getting API key: $e');
      throw Exception('API key retrieval failed: $e');
    }
  }
}
