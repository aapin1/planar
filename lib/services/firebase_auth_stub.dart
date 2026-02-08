// Stub implementation for Firebase Auth to avoid web build issues
// This file is used as a replacement for firebase_auth.dart in web builds

// Stub class for FirebaseAuth
class FirebaseAuth {
  // Singleton instance
  static final FirebaseAuth _instance = FirebaseAuth._();
  static FirebaseAuth get instance => _instance;
  
  // Private constructor
  FirebaseAuth._();
  
  // Stub for currentUser
  User? get currentUser => null;
  
  // Stub for authStateChanges
  Stream<User?> authStateChanges() {
    return Stream.value(null);
  }
}

// Stub class for User
class User {
  final String uid = '';
  final String? email = null;
  final String? displayName = null;
  final bool isAnonymous = true;
}
