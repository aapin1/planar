import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spec_architect/features/credits/domain/credits_state.dart';
import 'package:spec_architect/services/stripe_service.dart';

// This will generate the provider code
part 'credits_provider.g.dart';

/// Provider that manages the user's credit balance
/// Implements the "Pay-As-You-Go" credit system with secure backend sync
/// 
/// SECURITY: Credits are stored in Firestore and managed by Firebase Functions
/// Local storage is only used as a cache for faster UI updates
@riverpod
class Credits extends _$Credits {
  // Stripe service for purchases and backend communication
  late final StripeService _stripe;
  
  // SharedPreferences keys for local cache
  static const String _balanceKey = 'credits_balance';
  static const String _emailKey = 'credits_email';
  static const String _totalPurchasedKey = 'credits_total_purchased';
  static const String _totalUsedKey = 'credits_total_used';
  
  @override
  CreditsState build() {
    // Initialize the Stripe service
    _stripe = StripeService();
    
    // Load cached state first for fast UI, then sync with backend
    _loadCachedState();
    _syncWithBackend();
    
    // Return initial state (will be updated by sync)
    return CreditsState.initial();
  }
  
  /// Loads the cached credits state from SharedPreferences (fast local cache)
  Future<void> _loadCachedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load existing balance from cache
      final balance = prefs.getInt(_balanceKey);
      final email = prefs.getString(_emailKey);
      final totalPurchased = prefs.getInt(_totalPurchasedKey) ?? 0;
      final totalUsed = prefs.getInt(_totalUsedKey) ?? 0;
      
      // Only update if we have cached data
      if (balance != null) {
        state = state.copyWith(
          balance: balance,
          email: email,
          totalPurchased: totalPurchased,
          totalUsed: totalUsed,
        );
      }
    } catch (e) {
      print('Failed to load cached credits state: $e');
    }
  }
  
  /// Syncs credits with the backend (Firestore via Firebase Functions)
  /// This is the source of truth - local cache is just for fast UI
  Future<void> _syncWithBackend() async {
    try {
      // Initialize user on backend (creates if new, returns current credits)
      final credits = await _stripe.initUser();
      
      // Update state with backend data
      state = state.copyWith(balance: credits);
      
      // Update local cache
      await _saveCache();
    } catch (e) {
      print('Failed to sync with backend: $e');
      // Fall back to cached data if backend fails
    }
  }
  
  /// Refreshes credits from the backend
  /// Call this after payment to get updated balance
  Future<void> refreshCredits() async {
    try {
      state = state.copyWith(isLoading: true);
      
      // Get credits from backend
      final data = await _stripe.getCredits();
      
      // Update state with backend data
      state = state.copyWith(
        balance: data['credits'] as int,
        totalPurchased: data['totalPurchased'] as int,
        totalUsed: data['totalUsed'] as int,
        isLoading: false,
      );
      
      // Update local cache
      await _saveCache();
    } catch (e) {
      print('Failed to refresh credits: $e');
      state = state.copyWith(isLoading: false);
    }
  }
  
  /// Saves the credits state to local cache
  Future<void> _saveCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      await prefs.setInt(_balanceKey, state.balance);
      await prefs.setInt(_totalPurchasedKey, state.totalPurchased);
      await prefs.setInt(_totalUsedKey, state.totalUsed);
      
      if (state.email != null) {
        await prefs.setString(_emailKey, state.email!);
      }
    } catch (e) {
      print('Failed to save credits cache: $e');
    }
  }
  
  /// Checks if user can generate (has credits)
  bool canGenerate() {
    return state.canGenerate;
  }
  
  /// Uses one credit for a generation
  /// SECURITY: This calls the backend to deduct the credit
  /// Returns true if credit was deducted, false if insufficient balance
  Future<bool> useCredit() async {
    if (!state.canGenerate) {
      return false;
    }
    
    try {
      // Call backend to use credit (source of truth)
      final newBalance = await _stripe.useCredit();
      
      // Update local state with backend response
      state = state.copyWith(
        balance: newBalance,
        totalUsed: state.totalUsed + 1,
      );
      
      // Update local cache
      await _saveCache();
      
      return true;
    } catch (e) {
      print('Failed to use credit: $e');
      
      // If backend says no credits, update local state
      if (e.toString().contains('No credits available')) {
        state = state.copyWith(balance: 0);
        await _saveCache();
      }
      
      return false;
    }
  }
  
  /// Initiates purchase of a credit pack using Stripe Payment Sheet
  /// SECURITY: Payment is processed through backend, credits added via webhook
  Future<bool> purchasePack(CreditPack pack, {String? email}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      // Save email for future use
      if (email != null && email.isNotEmpty) {
        state = state.copyWith(email: email);
        await _saveCache();
      }
      
      // Use secure payment flow through backend
      final success = await _stripe.purchaseCredits(
        packId: pack.id,
        email: email ?? state.email,
      );
      
      if (success) {
        if (kIsWeb) {
          state = state.copyWith(isLoading: false);
          return true;
        }

        // Payment successful - credits will be added by webhook
        // Poll backend to get updated balance
        await Future.delayed(const Duration(seconds: 2));
        await refreshCredits();

        state = state.copyWith(isLoading: false);
        return true;
      } else {
        // User cancelled or payment failed
        state = state.copyWith(isLoading: false);
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Payment failed: ${e.toString()}',
      );
      return false;
    }
  }
  
  /// Clears all credits data (for logout/reset)
  Future<void> clearCredits() async {
    state = CreditsState.initial();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_balanceKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_totalPurchasedKey);
    await prefs.remove(_totalUsedKey);
  }
}
