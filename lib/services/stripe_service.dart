import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Service for handling Stripe payments with secure backend integration
/// 
/// SECURITY: All payment logic happens on the backend (Firebase Functions)
/// This service only handles UI and communicates with the backend
class StripeService {
  // Firebase Functions base URL - UPDATE THIS after deploying functions
  // Format: https://us-central1-YOUR-PROJECT-ID.cloudfunctions.net
  static const String _functionsBaseUrl = 'https://us-central1-YOUR-PROJECT-ID.cloudfunctions.net';
  
  // Stripe publishable key - get from Stripe Dashboard
  // Use pk_test_ for testing, pk_live_ for production
  static const String _publishableKey = 'pk_test_YOUR_PUBLISHABLE_KEY';
  
  // SharedPreferences key for storing user ID
  static const String _userIdKey = 'planar_user_id';
  
  // Cached user ID
  String? _userId;
  
  /// Initializes Stripe with the publishable key
  /// Call this in main.dart before runApp()
  static Future<void> initialize() async {
    // Set the publishable key for Stripe
    Stripe.publishableKey = _publishableKey;
    
    // For web, we need to set the merchant identifier
    if (kIsWeb) {
      Stripe.merchantIdentifier = 'merchant.com.planarai';
    }
    
    // Apply settings
    await Stripe.instance.applySettings();
  }
  
  /// Gets or creates a unique user ID for this device
  /// This ID is used to track credits in Firestore
  Future<String> getUserId() async {
    // Return cached ID if available
    if (_userId != null) return _userId!;
    
    // Try to load from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString(_userIdKey);
    
    // Generate new ID if not found
    if (_userId == null) {
      _userId = const Uuid().v4();
      await prefs.setString(_userIdKey, _userId!);
    }
    
    return _userId!;
  }
  
  /// Initializes user in Firestore (gives 1 free credit to new users)
  /// Returns the current credit balance
  Future<int> initUser() async {
    try {
      final userId = await getUserId();
      
      // Call backend to initialize user
      final response = await http.post(
        Uri.parse('$_functionsBaseUrl/initUser'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId}),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['credits'] as int;
      } else {
        throw Exception('Failed to initialize user: ${response.body}');
      }
    } catch (e) {
      print('Error initializing user: $e');
      rethrow;
    }
  }
  
  /// Gets current credit balance from Firestore
  Future<Map<String, dynamic>> getCredits() async {
    try {
      final userId = await getUserId();
      
      // Call backend to get credits
      final response = await http.get(
        Uri.parse('$_functionsBaseUrl/getCredits?userId=$userId'),
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to get credits: ${response.body}');
      }
    } catch (e) {
      print('Error getting credits: $e');
      rethrow;
    }
  }
  
  /// Uses one credit (called after successful generation)
  /// Returns the new credit balance
  Future<int> useCredit() async {
    try {
      final userId = await getUserId();
      
      // Call backend to use credit
      final response = await http.post(
        Uri.parse('$_functionsBaseUrl/useCredit'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': userId}),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['credits'] as int;
      } else if (response.statusCode == 402) {
        throw Exception('No credits available');
      } else {
        throw Exception('Failed to use credit: ${response.body}');
      }
    } catch (e) {
      print('Error using credit: $e');
      rethrow;
    }
  }
  
  /// Creates a PaymentIntent and returns the client secret
  /// This is the secure way to handle payments
  Future<Map<String, dynamic>> createPaymentIntent({
    required String packId,
    String? email,
  }) async {
    try {
      final userId = await getUserId();
      
      // Call backend to create PaymentIntent
      // The backend calculates the price - NEVER trust client-side prices
      final response = await http.post(
        Uri.parse('$_functionsBaseUrl/createPaymentIntent'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'packId': packId,
          'email': email,
        }),
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to create payment intent: ${response.body}');
      }
    } catch (e) {
      print('Error creating payment intent: $e');
      rethrow;
    }
  }
  
  /// Presents the Stripe payment sheet to the user
  /// Returns true if payment was successful
  Future<bool> presentPaymentSheet({
    required String clientSecret,
    String? email,
  }) async {
    try {
      // Initialize the payment sheet with the client secret
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'Planar AI',
          style: ThemeMode.dark,
          appearance: const PaymentSheetAppearance(
            colors: PaymentSheetAppearanceColors(
              background: Color(0xFF0A0E1A),
              primary: Color(0xFF00D9FF),
              componentBackground: Color(0xFF1A1F2E),
              componentText: Color(0xFFFFFFFF),
              secondaryText: Color(0xFF8B8D97),
              placeholderText: Color(0xFF6B6D77),
            ),
            shapes: PaymentSheetShape(
              borderRadius: 12,
              borderWidth: 1,
            ),
          ),
          billingDetails: email != null
              ? BillingDetails(email: email)
              : null,
        ),
      );
      
      // Present the payment sheet to the user
      await Stripe.instance.presentPaymentSheet();
      
      // If we get here, payment was successful
      // Credits will be added by the webhook on the backend
      return true;
      
    } on StripeException catch (e) {
      // User cancelled or payment failed
      print('Stripe error: ${e.error.localizedMessage}');
      return false;
    } catch (e) {
      print('Error presenting payment sheet: $e');
      return false;
    }
  }
  
  /// Complete payment flow: create intent, show sheet, return result
  /// This is the main method to call for purchasing credits
  Future<bool> purchaseCredits({
    required String packId,
    String? email,
  }) async {
    try {
      // Step 1: Create PaymentIntent on backend
      final intentData = await createPaymentIntent(
        packId: packId,
        email: email,
      );
      
      final clientSecret = intentData['clientSecret'] as String;
      
      // Step 2: Present payment sheet to user
      final success = await presentPaymentSheet(
        clientSecret: clientSecret,
        email: email,
      );
      
      // Step 3: If successful, credits are added by webhook
      // The app should poll getCredits() to update the UI
      return success;
      
    } catch (e) {
      print('Error purchasing credits: $e');
      return false;
    }
  }
}
