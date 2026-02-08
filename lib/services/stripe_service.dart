import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:spec_architect/services/auth_service.dart';

/// Service for handling Stripe payments with secure backend integration
/// 
/// SECURITY: All payment logic happens on the backend (Firebase Functions)
/// This service only handles UI and communicates with the backend
class StripeService {
  // Firebase Functions base URL
  static const String _functionsBaseUrl = String.fromEnvironment(
    'FUNCTIONS_BASE_URL',
    defaultValue: 'https://us-central1-sigil-a5a2d.cloudfunctions.net',
  );
  
  // Stripe publishable key (live key)
  static const String _publishableKey = String.fromEnvironment(
    'STRIPE_PUBLISHABLE_KEY',
    defaultValue: 'pk_live_51SrMZ1RwHNZUtYfv9Vhuq8Dl1DoB5toCDMNdSJJEcEHRjC04QXewuTrboOaghPtHh5vqCKWjwGBM7McZpX4i3U9d00Oy6OP5cR',
  );

  // App base URL for web redirects
  static const String _appBaseUrl = String.fromEnvironment(
    'APP_BASE_URL',
    defaultValue: 'https://planar-67983.web.app',
  );

  // Merchant identifier for Apple Pay (optional)
  static const String _merchantIdentifier = String.fromEnvironment(
    'STRIPE_MERCHANT_IDENTIFIER',
    defaultValue: '',
  );
  
  // Cached user ID
  String? _userId;
  
  final AuthService _authService = AuthService();

  /// Creates a Stripe Checkout session for web payments
  Future<String> createCheckoutSession({
    required String packId,
    String? email,
  }) async {
    try {
      final userId = await getUserId();

      final response = await http.post(
        Uri.parse('$_functionsBaseUrl/createCheckoutSession'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'packId': packId,
          'email': email,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final url = data['url'] as String?;
        if (url == null || url.isEmpty) {
          throw Exception('Checkout URL missing from response');
        }
        return url;
      } else {
        throw Exception('Failed to create checkout session: ${response.body}');
      }
    } catch (e) {
      print('Error creating checkout session: $e');
      rethrow;
    }
  }
  
  /// Initializes Stripe with the publishable key
  /// Call this in main.dart before runApp()
  static Future<void> initialize() async {
    // Set the publishable key for Stripe
    Stripe.publishableKey = _publishableKey;
    
    // For web, we need to set the merchant identifier
    if (!kIsWeb && _merchantIdentifier.isNotEmpty) {
      Stripe.merchantIdentifier = _merchantIdentifier;
    }
    
    // Apply settings
    await Stripe.instance.applySettings();
  }
  
  /// Gets a unique user ID
  /// Uses device ID as fallback for web
  /// This ID is used to track credits in Firestore
  Future<String> getUserId() async {
    // Return cached ID if available
    if (_userId != null) {
      return _userId!;
    }

    final userId = await _authService.getUserId();
    _userId = userId;
    return userId;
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
          returnURL: kIsWeb ? _appBaseUrl : null,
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
      if (kIsWeb) {
        final checkoutUrl = await createCheckoutSession(
          packId: packId,
          email: email,
        );

        final launched = await launchUrl(
          Uri.parse(checkoutUrl),
          mode: LaunchMode.platformDefault,
          webOnlyWindowName: '_blank',
        );

        if (!launched) {
          throw Exception('Failed to open Stripe checkout.');
        }

        return true;
      }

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
