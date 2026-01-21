/// Credits system state for the "Pay-As-You-Go" model
/// Currency: "Planar Charge" (⚡️)

/// Represents a credit pack that users can purchase
class CreditPack {
  /// Unique identifier for this pack
  final String id;
  
  /// Display name (e.g., "Starter Pack")
  final String name;
  
  /// Number of credits in this pack
  final int credits;
  
  /// Price in USD
  final double price;
  
  /// Price per credit (for display)
  double get pricePerCredit => price / credits;
  
  /// Whether this is the best value pack
  final bool isBestValue;
  
  /// Lemon Squeezy variant ID for one-time purchase
  final String variantId;

  const CreditPack({
    required this.id,
    required this.name,
    required this.credits,
    required this.price,
    required this.variantId,
    this.isBestValue = false,
  });
}

/// Available credit packs for purchase
class CreditPacks {
  // Private constructor
  CreditPacks._();
  
  /// Standard Pack - 5 credits for $5 ($1.00 per app)
  static const standard = CreditPack(
    id: 'standard',
    name: 'Standard',
    credits: 5,
    price: 5,
    variantId: '', // Will use Stripe price ID
  );
  
  /// Value Pack - 12 credits for $10 ($0.83 per app) - best value
  static const value = CreditPack(
    id: 'value',
    name: 'Value Pack',
    credits: 12,
    price: 10,
    variantId: '', // Will use Stripe price ID
    isBestValue: true,
  );
  
  /// All available packs
  static const List<CreditPack> all = [standard, value];
}

/// Represents the user's credit balance state
class CreditsState {
  /// Current credit balance
  final int balance;
  
  /// User's email (for Stripe)
  final String? email;
  
  /// Stripe customer ID
  final String? customerId;
  
  /// Whether credits are currently loading
  final bool isLoading;
  
  /// Error message if something went wrong
  final String? errorMessage;
  
  /// Total credits ever purchased (for analytics)
  final int totalPurchased;
  
  /// Total credits ever used (for analytics)
  final int totalUsed;

  const CreditsState({
    this.balance = 0,
    this.email,
    this.customerId,
    this.isLoading = false,
    this.errorMessage,
    this.totalPurchased = 0,
    this.totalUsed = 0,
  });

  /// Creates the initial state for new users (1 free credit)
  factory CreditsState.initial() {
    return const CreditsState(
      balance: 1, // New users get 1 free credit
    );
  }

  /// Creates a copy with the given fields replaced
  CreditsState copyWith({
    int? balance,
    String? email,
    String? customerId,
    bool? isLoading,
    String? errorMessage,
    int? totalPurchased,
    int? totalUsed,
  }) {
    return CreditsState(
      balance: balance ?? this.balance,
      email: email ?? this.email,
      customerId: customerId ?? this.customerId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      totalPurchased: totalPurchased ?? this.totalPurchased,
      totalUsed: totalUsed ?? this.totalUsed,
    );
  }

  /// Check if user has enough credits to generate
  bool get canGenerate => balance > 0;

  /// Check if user is out of credits
  bool get isOutOfCredits => balance <= 0;

  /// Check if balance is low (1 credit left)
  bool get isLowBalance => balance == 1;
}
