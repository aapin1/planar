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
      _isInitialized = result ?? true;
      return _isInitialized;
    } catch (e) {
      // On web, assume it works
      _isInitialized = true;
      return true;
    }
  }
  
  /// Start listening
  Future<bool> startListening({
    required Function(String) onResult,
    Function(bool)? onStatusChange,
    Function(String)? onError,
    String? existingText,
  }) async {
    // Increment session ID - any results from old sessions will be ignored
    _sessionId++;
    final currentSession = _sessionId;
    
    // Store base text for appending
    _baseText = existingText ?? '';
    _onResult = onResult;
    
    // Initialize if needed
    if (!_isInitialized) {
      final ok = await initialize();
      if (!ok) {
        if (onError != null) onError('Could not initialize');
        return false;
      }
    }
    
    // Stop any existing session
    if (_speech.isListening) {
      try {
        await _speech.stop();
      } catch (e) {
        // Ignore
      }
    }
    
    _active = true;
    if (onStatusChange != null) onStatusChange(true);
    
    try {
      // Start listening
      final started = await _speech.listen(
        onResult: (SpeechRecognitionResult result) {
          // Ignore if from old session or not active
          if (currentSession != _sessionId || !_active) {
            return;
          }
          
          String text = result.recognizedWords;
          if (text.isEmpty) return;
          
          // Capitalize first letter
          text = text[0].toUpperCase() + text.substring(1);
          
          // Combine with base text
          String fullText = _baseText.isEmpty ? text : '$_baseText $text';
          
          // Send to callback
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
      
      // Handle null on web
      if (started == null || started == true) {
        return true;
      }
      
      _active = false;
      if (onError != null) onError('Failed to start listening');
      return false;
    } catch (e) {
      _active = false;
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
