import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

/// Simple speech-to-text service
class SpeechService {
  // Speech instance - keep it alive
  final SpeechToText _speech = SpeechToText();
  
  // Status
  bool _isInitialized = false;
  bool _active = false;
  
  // Store text for appending
  String _baseText = '';
  
  // Current session ID to ignore old results
  int _sessionId = 0;
  
  // Callbacks
  Function(String)? _onResult;
  
  /// Initialize - call this early
  Future<bool> initialize() async {
    if (_isInitialized) return true;
    
    try {
      final result = await _speech.initialize(
        onError: (error) {
          if (kDebugMode) print('Speech error: ${error.errorMsg}');
        },
        debugLogging: kDebugMode,
      );
      _isInitialized = result;
      return _isInitialized;
    } catch (e) {
      print('Speech initialization error: $e');
      return false;
    }
  }
  
  /// Start listening
  Future<bool> startListening({
    required Function(String) onResult,
    Function(bool)? onStatusChange,
    Function(String)? onError,
    String? existingText,
  }) async {
    _sessionId++;
    final currentSession = _sessionId;
    _baseText = existingText ?? '';
    _onResult = onResult;
    
    // Initialize if needed
    if (!_isInitialized) {
      final ok = await initialize();
      if (!ok) {
        if (onError != null) onError('Could not initialize speech recognition');
        return false;
      }
    }
    
    // Stop any existing session
    if (_speech.isListening) {
      await _speech.stop();
    }
    
    _active = true;
    if (onStatusChange != null) onStatusChange(true);
    
    try {
      // Start listening - this returns immediately, results come via callback
      await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          if (currentSession != _sessionId || !_active) return;
          
          String text = result.recognizedWords;
          if (text.isEmpty) return;
          
          // Capitalize first letter
          text = text[0].toUpperCase() + text.substring(1);
          
          // Combine with base text
          String fullText = _baseText.isEmpty ? text : '$_baseText $text';
          
          if (_onResult != null) {
            _onResult!(result.finalResult ? fullText : '$fullText...');
          }
        },
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 5),
        partialResults: true,
        cancelOnError: false,
        listenMode: ListenMode.dictation,
      );
      return true;
    } catch (e) {
      print('Error starting speech recognition: $e');
      _active = false;
      if (onStatusChange != null) onStatusChange(false);
      if (onError != null) onError('Error: $e');
      return false;
    }
  }
  
  /// Stop listening - immediate
  Future<void> stopListening() async {
    // Increment session to invalidate pending results
    _sessionId++;
    _active = false;
    _onResult = null;
    
    // Stop the speech recognition
    try {
      await _speech.stop();
    } catch (e) {
      // Ignore
    }
  }
  
  /// Check availability
  Future<bool> isAvailable() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _isInitialized;
  }
  
  /// Is currently listening
  bool get isListening => _active;
}
