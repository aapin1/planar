import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:spec_architect/features/subscription/domain/subscription_state.dart';

/// Data returned from subscription status check
class SubscriptionData {
  final SubscriptionTier tier;
  final bool isActive;
  final DateTime? expiresAt;

  const SubscriptionData({
    required this.tier,
    required this.isActive,
    this.expiresAt,
  });
}

/// Service for interacting with Lemon Squeezy API
/// Handles checkout creation and subscription verification
class LemonSqueezyService {
  // Lemon Squeezy API base URL
  static const String _baseUrl = 'https://api.lemonsqueezy.com/v1';
  
  // Your Lemon Squeezy store ID (replace with actual)
  static const String _storeId = 'YOUR_STORE_ID';
  
  // API key for server-side operations (should be in backend, not client)
  // This is here for reference - actual implementation should use a backend
  static const String _apiKey = 'YOUR_API_KEY';
  
  /// Creates a checkout URL for a specific variant
  /// Returns the checkout URL to redirect the user to
  Future<String> createCheckout({
    required String variantId,
    String? email,
    Map<String, dynamic>? customData,
  }) async {
    // In production, this should call YOUR backend which then calls Lemon Squeezy
    // The backend holds the API key securely
    // For now, we'll construct a direct checkout URL
    
    // Lemon Squeezy checkout URL format:
    // https://[store].lemonsqueezy.com/checkout/buy/[variant_id]
    
    // Build checkout URL with optional parameters
    final baseCheckoutUrl = 'https://planarai.lemonsqueezy.com/checkout/buy/$variantId';
    
    final queryParams = <String, String>{};
    
    // Pre-fill email if provided
    if (email != null && email.isNotEmpty) {
      queryParams['checkout[email]'] = email;
    }
    
    // Add custom data for webhook identification
    if (customData != null) {
      queryParams['checkout[custom][user_data]'] = jsonEncode(customData);
    }
    
    // Enable dark mode to match our UI
    queryParams['dark'] = '1';
    
    // Build final URL
    if (queryParams.isNotEmpty) {
      final queryString = queryParams.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');
      return '$baseCheckoutUrl?$queryString';
    }
    
    return baseCheckoutUrl;
  }
  
  /// Opens the checkout URL in a new browser tab
  Future<void> openCheckout(String checkoutUrl) async {
    final uri = Uri.parse(checkoutUrl);
    
    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } else {
      throw Exception('Could not launch checkout URL');
    }
  }
  
  /// Gets the subscription status for a customer
  /// In production, this should call YOUR backend
  Future<SubscriptionData?> getSubscriptionStatus(String customerId) async {
    // In production, this would call your backend endpoint:
    // GET /api/subscription/status?customer_id=xxx
    // Your backend would then call Lemon Squeezy API with the API key
    
    // For now, return null (no active subscription)
    // This will be replaced with actual API call when backend is set up
    
    if (kDebugMode) {
      print('getSubscriptionStatus called for customer: $customerId');
      print('Note: Implement backend endpoint for production');
    }
    
    return null;
  }
  
  /// Validates a webhook signature from Lemon Squeezy
  /// This should be done on the backend, not client-side
  bool validateWebhookSignature({
    required String payload,
    required String signature,
    required String secret,
  }) {
    // Lemon Squeezy uses HMAC-SHA256 for webhook signatures
    // This should be implemented on your backend
    // The secret is your webhook signing secret from Lemon Squeezy
    
    // Example (pseudo-code for backend):
    // const crypto = require('crypto');
    // const hash = crypto.createHmac('sha256', secret)
    //   .update(payload)
    //   .digest('hex');
    // return hash === signature;
    
    throw UnimplementedError(
      'Webhook validation should be done on the backend',
    );
  }
}

/// Webhook event types from Lemon Squeezy
enum LemonSqueezyWebhookEvent {
  /// Subscription created
  subscriptionCreated,
  
  /// Subscription updated (e.g., plan change)
  subscriptionUpdated,
  
  /// Subscription cancelled
  subscriptionCancelled,
  
  /// Subscription expired
  subscriptionExpired,
  
  /// Subscription resumed
  subscriptionResumed,
  
  /// Payment successful
  subscriptionPaymentSuccess,
  
  /// Payment failed
  subscriptionPaymentFailed,
  
  /// Order created (for one-time purchases like lifetime)
  orderCreated,
  
  /// Order refunded
  orderRefunded,
}

/// Structure for webhook payload (for backend reference)
class WebhookPayload {
  /// The event type
  final LemonSqueezyWebhookEvent event;
  
  /// Customer email
  final String email;
  
  /// Customer ID
  final String customerId;
  
  /// Subscription/Order ID
  final String? subscriptionId;
  
  /// Variant ID (to determine tier)
  final String variantId;
  
  /// Status (active, cancelled, expired, etc.)
  final String status;
  
  /// Renewal date (for subscriptions)
  final DateTime? renewsAt;
  
  /// Custom data passed during checkout
  final Map<String, dynamic>? customData;

  const WebhookPayload({
    required this.event,
    required this.email,
    required this.customerId,
    this.subscriptionId,
    required this.variantId,
    required this.status,
    this.renewsAt,
    this.customData,
  });

  /// Parse webhook payload from JSON
  factory WebhookPayload.fromJson(Map<String, dynamic> json) {
    final meta = json['meta'] as Map<String, dynamic>;
    final data = json['data'] as Map<String, dynamic>;
    final attributes = data['attributes'] as Map<String, dynamic>;
    
    // Determine event type
    final eventName = meta['event_name'] as String;
    final event = _parseEventType(eventName);
    
    return WebhookPayload(
      event: event,
      email: attributes['user_email'] as String,
      customerId: attributes['customer_id'].toString(),
      subscriptionId: data['id']?.toString(),
      variantId: attributes['variant_id'].toString(),
      status: attributes['status'] as String,
      renewsAt: attributes['renews_at'] != null 
          ? DateTime.parse(attributes['renews_at'] as String)
          : null,
      customData: attributes['custom_data'] as Map<String, dynamic>?,
    );
  }

  static LemonSqueezyWebhookEvent _parseEventType(String eventName) {
    switch (eventName) {
      case 'subscription_created':
        return LemonSqueezyWebhookEvent.subscriptionCreated;
      case 'subscription_updated':
        return LemonSqueezyWebhookEvent.subscriptionUpdated;
      case 'subscription_cancelled':
        return LemonSqueezyWebhookEvent.subscriptionCancelled;
      case 'subscription_expired':
        return LemonSqueezyWebhookEvent.subscriptionExpired;
      case 'subscription_resumed':
        return LemonSqueezyWebhookEvent.subscriptionResumed;
      case 'subscription_payment_success':
        return LemonSqueezyWebhookEvent.subscriptionPaymentSuccess;
      case 'subscription_payment_failed':
        return LemonSqueezyWebhookEvent.subscriptionPaymentFailed;
      case 'order_created':
        return LemonSqueezyWebhookEvent.orderCreated;
      case 'order_refunded':
        return LemonSqueezyWebhookEvent.orderRefunded;
      default:
        return LemonSqueezyWebhookEvent.subscriptionUpdated;
    }
  }
}
