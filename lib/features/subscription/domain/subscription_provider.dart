import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spec_architect/features/subscription/domain/subscription_state.dart';
import 'package:spec_architect/services/lemon_squeezy_service.dart';

// This will generate the provider code
part 'subscription_provider.g.dart';

/// Provider that manages the user's subscription state
/// Handles checking subscription status and initiating checkout
@riverpod
class Subscription extends _$Subscription {
  // Lemon Squeezy service instance
  late final LemonSqueezyService _lemonSqueezy;
  
  // SharedPreferences keys for local caching
  static const String _tierKey = 'subscription_tier';
  static const String _emailKey = 'subscription_email';
  static const String _customerIdKey = 'subscription_customer_id';
  static const String _expiresAtKey = 'subscription_expires_at';
  
  @override
  SubscriptionState build() {
    // Initialize the Lemon Squeezy service
    _lemonSqueezy = LemonSqueezyService();
    
    // Load cached subscription state on init
    _loadCachedState();
    
    // Return initial state
    return SubscriptionState.initial();
  }
  
  /// Loads the cached subscription state from SharedPreferences
  Future<void> _loadCachedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Get cached tier
      final tierString = prefs.getString(_tierKey);
      final tier = tierString != null 
          ? SubscriptionTier.values.firstWhere(
              (t) => t.name == tierString,
              orElse: () => SubscriptionTier.free,
            )
          : SubscriptionTier.free;
      
      // Get cached email
      final email = prefs.getString(_emailKey);
      
      // Get cached customer ID
      final customerId = prefs.getString(_customerIdKey);
      
      // Get cached expiration
      final expiresAtString = prefs.getString(_expiresAtKey);
      final expiresAt = expiresAtString != null 
          ? DateTime.tryParse(expiresAtString) 
          : null;
      
      // Check if subscription is still active
      final isActive = tier != SubscriptionTier.free && 
          (tier == SubscriptionTier.lifetime || 
           (expiresAt != null && expiresAt.isAfter(DateTime.now())));
      
      // Update state with cached values
      state = state.copyWith(
        tier: isActive ? tier : SubscriptionTier.free,
        isActive: isActive,
        email: email,
        customerId: customerId,
        expiresAt: expiresAt,
      );
    } catch (e) {
      // Silently fail - user will just be on free tier
      print('Failed to load cached subscription state: $e');
    }
  }
  
  /// Saves the subscription state to SharedPreferences
  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setString(_tierKey, state.tier.name);
      
      if (state.email != null) {
        await prefs.setString(_emailKey, state.email!);
      }
      
      if (state.customerId != null) {
        await prefs.setString(_customerIdKey, state.customerId!);
      }
      
      if (state.expiresAt != null) {
        await prefs.setString(_expiresAtKey, state.expiresAt!.toIso8601String());
      }
    } catch (e) {
      print('Failed to save subscription state: $e');
    }
  }
  
  /// Checks if the user can access a premium template
  /// Shows paywall if they cannot
  bool canAccessTemplate(String templateId) {
    return state.canAccessTemplate(templateId);
  }
  
  /// Initiates checkout for a pricing plan
  /// Opens Lemon Squeezy checkout in a new tab
  Future<void> checkout(PricingPlan plan, {String? email}) async {
    if (plan.variantId.isEmpty) {
      // Free plan - no checkout needed
      return;
    }
    
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      // Generate checkout URL
      final checkoutUrl = await _lemonSqueezy.createCheckout(
        variantId: plan.variantId,
        email: email,
      );
      
      // Open checkout in new tab
      await _lemonSqueezy.openCheckout(checkoutUrl);
      
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to start checkout: ${e.toString()}',
      );
    }
  }
  
  /// Updates the subscription state after successful payment
  /// Called by webhook handler or manual verification
  Future<void> activateSubscription({
    required SubscriptionTier tier,
    required String email,
    String? customerId,
    String? subscriptionId,
    DateTime? expiresAt,
  }) async {
    state = state.copyWith(
      tier: tier,
      isActive: true,
      email: email,
      customerId: customerId,
      subscriptionId: subscriptionId,
      expiresAt: expiresAt,
    );
    
    // Save to local storage
    await _saveState();
  }
  
  /// Verifies the subscription status with Lemon Squeezy
  /// Used to refresh status or verify after checkout
  Future<void> verifySubscription() async {
    if (state.customerId == null) {
      return;
    }
    
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      final subscriptionData = await _lemonSqueezy.getSubscriptionStatus(
        state.customerId!,
      );
      
      if (subscriptionData != null) {
        state = state.copyWith(
          tier: subscriptionData.tier,
          isActive: subscriptionData.isActive,
          expiresAt: subscriptionData.expiresAt,
          isLoading: false,
        );
        
        await _saveState();
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to verify subscription: ${e.toString()}',
      );
    }
  }
  
  /// Clears the subscription (for logout or testing)
  Future<void> clearSubscription() async {
    state = SubscriptionState.initial();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tierKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_customerIdKey);
    await prefs.remove(_expiresAtKey);
  }
}
