import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spec_architect/firebase_options.dart';

/// Service for handling Firebase Authentication
/// 
/// Provides methods for user authentication, registration, and profile management
class AuthService {
  // Firebase Auth instance
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Google Sign In instance for web and mobile
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  
  // Key for storing anonymous user ID in SharedPreferences
  static const String _anonymousUserIdKey = 'planar_anonymous_user_id';
  
  /// Get the current user
  User? get currentUser => _auth.currentUser;
  
  /// Stream of authentication state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  /// Check if user is signed in
  bool get isSignedIn => _auth.currentUser != null;
  
  /// Get user ID - returns Firebase Auth UID if signed in,
  /// or a persistent anonymous ID if not signed in
  Future<String> getUserId() async {
    await ensureInitialized();
    // If user is signed in with Firebase Auth, use their UID
    if (_auth.currentUser != null) {
      return _auth.currentUser!.uid;
    }
    
    // Otherwise, use a persistent anonymous ID stored in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    String? anonymousId = prefs.getString(_anonymousUserIdKey);
    
    if (anonymousId == null) {
      // Generate a random ID for new users
      anonymousId = 'anon_${DateTime.now().millisecondsSinceEpoch}_${(1000 + (1000 * Random().nextDouble()).toInt())}';
      await prefs.setString(_anonymousUserIdKey, anonymousId);
    }
    
    return anonymousId;
  }
  
  /// Sign up with email and password
  Future<UserCredential> signUpWithEmail(String email, String password) async {
    try {
      await ensureInitialized();
      // Create user with email and password
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // If we had an anonymous ID, migrate data to the new user account
      await _migrateAnonymousData(credential.user!.uid);
      
      return credential;
    } catch (e) {
      print('Error signing up with email: $e');
      rethrow;
    }
  }
  
  /// Sign in with email and password
  Future<UserCredential> signInWithEmail(String email, String password) async {
    try {
      await ensureInitialized();
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // If we had an anonymous ID, migrate data to the existing user account
      await _migrateAnonymousData(credential.user!.uid);
      
      return credential;
    } catch (e) {
      print('Error signing in with email: $e');
      rethrow;
    }
  }
  
  /// Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      await ensureInitialized();
      if (kIsWeb) {
        final credential = await _auth.signInWithPopup(GoogleAuthProvider());
        if (credential.user != null) {
          await _migrateAnonymousData(credential.user!.uid);
        }
        return credential;
      }
      // Begin interactive sign in process
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // User canceled the sign-in flow
        return null;
      }
      
      // Obtain auth details from request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Create new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      
      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);
      
      // If we had an anonymous ID, migrate data to the Google user account
      await _migrateAnonymousData(userCredential.user!.uid);
      
      return userCredential;
    } catch (e) {
      print('Error signing in with Google: $e');
      rethrow;
    }
  }
  
  /// Sign out
  Future<void> signOut() async {
    try {
      await ensureInitialized();
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      rethrow;
    }
  }
  
  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await ensureInitialized();
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Error sending password reset email: $e');
      rethrow;
    }
  }
  
  /// Update user profile
  Future<void> updateProfile({String? displayName, String? photoURL}) async {
    try {
      await ensureInitialized();
      if (_auth.currentUser != null) {
        await _auth.currentUser!.updateDisplayName(displayName);
        await _auth.currentUser!.updatePhotoURL(photoURL);
      }
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }
  
  /// Migrate anonymous user data to authenticated user
  /// This should be called when a user signs in or registers
  Future<void> _migrateAnonymousData(String newUserId) async {
    try {
      // Get the anonymous ID if it exists
      final prefs = await SharedPreferences.getInstance();
      final anonymousId = prefs.getString(_anonymousUserIdKey);
      
      if (anonymousId != null && anonymousId.startsWith('anon_')) {
        // TODO: Implement data migration in Firestore
        // This would move credits, purchase history, etc. from the anonymous
        // user document to the authenticated user document
        
        // After migration, clear the anonymous ID
        await prefs.remove(_anonymousUserIdKey);
      }
    } catch (e) {
      print('Error migrating anonymous data: $e');
      // Don't rethrow - this is a background operation that shouldn't
      // interrupt the sign-in flow if it fails
    }
  }

  /// Ensure Firebase is initialized before using Firebase Auth
  Future<void> ensureInitialized() async {
    if (Firebase.apps.isNotEmpty) {
      return;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      debugPrint('Error initializing Firebase Auth: $e');
    }
  }
}
