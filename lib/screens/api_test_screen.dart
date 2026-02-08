import 'package:flutter/material.dart';
import '../services/simple_api_test.dart';

/// A screen to test API connections
class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  bool _isLoading = false;
  String _result = '';
  
  Future<void> _testOpenAIKey() async {
    setState(() {
      _isLoading = true;
      _result = 'Testing OpenAI API key...';
    });
    
    try {
      final result = await SimpleApiTest.testGetOpenAIKey();
      
      setState(() {
        _isLoading = false;
        _result = 'Test Result:\n${result.toString()}';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _result = 'Error: $e';
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Test'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _isLoading ? null : _testOpenAIKey,
                child: const Text('Test OpenAI API Connection'),
              ),
              const SizedBox(height: 20),
              if (_isLoading)
                const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: SingleChildScrollView(
                    child: Text(_result),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
