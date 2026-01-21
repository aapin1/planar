/// Represents the user's subscription tier
enum SubscriptionTier {
  /// Free tier - basic templates only
  free,
  
  /// Pro tier - access to all templates including premium
  pro,
  
  /// Lifetime tier - permanent pro access
  lifetime,
}

/// Represents a premium template that requires Pro tier
class PremiumTemplate {
  /// Unique identifier for this template
  final String id;
  
  /// Display name of the template
  final String name;
  
  /// Description of what this template provides
  final String description;
  
  /// Icon key for display
  final String iconKey;
  
  /// Tags for categorization
  final List<String> tags;

  const PremiumTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.iconKey,
    this.tags = const [],
  });
}

/// List of premium templates that require Pro tier
class PremiumTemplates {
  // Private constructor
  PremiumTemplates._();
  
  /// SaaS Boilerplate - complete SaaS starter with auth, billing, dashboard
  static const saasBoilerplate = PremiumTemplate(
    id: 'saas_boilerplate',
    name: 'SaaS Boilerplate',
    description: 'Complete SaaS starter with authentication, Stripe billing, admin dashboard, and multi-tenancy support.',
    iconKey: 'building',
    tags: ['saas', 'stripe', 'auth', 'dashboard'],
  );
  
  /// AI Agent Swarm - multi-agent AI architecture
  static const aiAgentSwarm = PremiumTemplate(
    id: 'ai_agent_swarm',
    name: 'AI Agent Swarm',
    description: 'Multi-agent AI architecture with orchestration, memory, and tool-use patterns for complex AI workflows.',
    iconKey: 'cpu',
    tags: ['ai', 'agents', 'llm', 'orchestration'],
  );
  
  /// E-Commerce Platform - full shopping experience
  static const ecommercePlatform = PremiumTemplate(
    id: 'ecommerce_platform',
    name: 'E-Commerce Platform',
    description: 'Full-featured e-commerce with cart, checkout, inventory management, and order tracking.',
    iconKey: 'shopping_cart',
    tags: ['ecommerce', 'payments', 'inventory'],
  );
  
  /// Real-time Collaboration - multiplayer/collab features
  static const realtimeCollab = PremiumTemplate(
    id: 'realtime_collab',
    name: 'Real-time Collaboration',
    description: 'Multiplayer collaboration features with presence, cursors, and conflict resolution.',
    iconKey: 'users',
    tags: ['realtime', 'collaboration', 'websockets'],
  );
  
  /// All premium templates
  static const List<PremiumTemplate> all = [
    saasBoilerplate,
    aiAgentSwarm,
    ecommercePlatform,
    realtimeCollab,
  ];
  
  /// Check if a template ID is premium
  static bool isPremium(String templateId) {
    return all.any((t) => t.id == templateId);
  }
}

/// Represents the user's subscription state
class SubscriptionState {
  /// The user's current subscription tier
  final SubscriptionTier tier;
  
  /// Whether the user has an active subscription
  final bool isActive;
  
  /// The user's email (for Lemon Squeezy)
  final String? email;
  
  /// Lemon Squeezy customer ID
  final String? customerId;
  
  /// Lemon Squeezy subscription ID
  final String? subscriptionId;
  
  /// When the subscription expires (null for lifetime)
  final DateTime? expiresAt;
  
  /// Whether the subscription is currently loading
  final bool isLoading;
  
  /// Error message if subscription check failed
  final String? errorMessage;

  const SubscriptionState({
    this.tier = SubscriptionTier.free,
    this.isActive = false,
    this.email,
    this.customerId,
    this.subscriptionId,
    this.expiresAt,
    this.isLoading = false,
    this.errorMessage,
  });

  /// Creates the initial state (free tier)
  factory SubscriptionState.initial() {
    return const SubscriptionState();
  }

  /// Creates a copy with the given fields replaced
  SubscriptionState copyWith({
    SubscriptionTier? tier,
    bool? isActive,
    String? email,
    String? customerId,
    String? subscriptionId,
    DateTime? expiresAt,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SubscriptionState(
      tier: tier ?? this.tier,
      isActive: isActive ?? this.isActive,
      email: email ?? this.email,
      customerId: customerId ?? this.customerId,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      expiresAt: expiresAt ?? this.expiresAt,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  /// Check if user has access to premium templates
  bool get hasPremiumAccess {
    return tier == SubscriptionTier.pro || tier == SubscriptionTier.lifetime;
  }

  /// Check if user can access a specific template
  bool canAccessTemplate(String templateId) {
    // Free templates are always accessible
    if (!PremiumTemplates.isPremium(templateId)) {
      return true;
    }
    // Premium templates require pro/lifetime tier
    return hasPremiumAccess;
  }
}

/// Pricing plan for display
class PricingPlan {
  /// Plan identifier
  final String id;
  
  /// Display name
  final String name;
  
  /// Price in dollars
  final double price;
  
  /// Billing period (e.g., 'month', 'year', 'lifetime')
  final String period;
  
  /// List of features included
  final List<String> features;
  
  /// Whether this is the recommended plan
  final bool isRecommended;
  
  /// Lemon Squeezy variant ID for checkout
  final String variantId;

  const PricingPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.features,
    required this.variantId,
    this.isRecommended = false,
  });
}

/// Available pricing plans
class PricingPlans {
  // Private constructor
  PricingPlans._();
  
  /// Free tier
  static const free = PricingPlan(
    id: 'free',
    name: 'Free',
    price: 0,
    period: 'forever',
    variantId: '',
    features: [
      'Basic app templates',
      'Standard tech stacks',
      'Community support',
      '5 generations per day',
    ],
  );
  
  /// Pro Monthly
  static const proMonthly = PricingPlan(
    id: 'pro_monthly',
    name: 'Pro',
    price: 9,
    period: 'month',
    variantId: 'YOUR_LEMON_SQUEEZY_MONTHLY_VARIANT_ID',
    features: [
      'All premium templates',
      'SaaS Boilerplate',
      'AI Agent Swarm',
      'E-Commerce Platform',
      'Unlimited generations',
      'Priority support',
      'Early access to new templates',
    ],
  );
  
  /// Pro Yearly (discounted)
  static const proYearly = PricingPlan(
    id: 'pro_yearly',
    name: 'Pro',
    price: 79,
    period: 'year',
    variantId: 'YOUR_LEMON_SQUEEZY_YEARLY_VARIANT_ID',
    isRecommended: true,
    features: [
      'All premium templates',
      'SaaS Boilerplate',
      'AI Agent Swarm',
      'E-Commerce Platform',
      'Unlimited generations',
      'Priority support',
      'Early access to new templates',
      '2 months free!',
    ],
  );
  
  /// Lifetime (one-time payment)
  static const lifetime = PricingPlan(
    id: 'lifetime',
    name: 'Lifetime',
    price: 199,
    period: 'one-time',
    variantId: 'YOUR_LEMON_SQUEEZY_LIFETIME_VARIANT_ID',
    features: [
      'Everything in Pro, forever',
      'All future templates included',
      'Lifetime updates',
      'No recurring payments',
      'Support the indie developer!',
    ],
  );
  
  /// All available plans
  static const List<PricingPlan> all = [free, proMonthly, proYearly, lifetime];
  
  /// Paid plans only
  static const List<PricingPlan> paid = [proMonthly, proYearly, lifetime];
}
