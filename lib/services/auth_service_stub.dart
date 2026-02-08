// Stub implementation for AuthService to avoid web build issues
// This file is used as a replacement for auth_service.dart in web builds

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class AuthService {
  // SharedPreferences key for storing user ID
  static const String _userIdKey = 'planar_user_id';
  
  // UUID generator for anonymous IDs
  final Uuid _uuid = const Uuid();
  
  // Get user ID from SharedPreferences or generate a new one
  Future<String> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString(_userIdKey);
    
    if (userId == null) {
      // Generate a new UUID
      userId = _uuid.v4();
      // Store it for future use
      await prefs.setString(_userIdKey, userId);
    }
    
    return userId;
  }
  
  // Stub for isSignedIn
  Future<bool> isSignedIn() async {
    return false;
  }
  
  // Stub for signInAnonymously
  Future<void> signInAnonymously() async {
    // Do nothing
  }
  
  // Stub for signOut
  Future<void> signOut() async {
    // Do nothing
  }
}
