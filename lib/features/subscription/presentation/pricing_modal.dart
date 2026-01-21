import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:animate_do/animate_do.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';
import 'package:spec_architect/features/subscription/domain/subscription_state.dart';
import 'package:spec_architect/features/subscription/domain/subscription_provider.dart';

/// Shows the pricing modal as a bottom sheet or dialog
Future<void> showPricingModal(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const PricingModal(),
  );
}

/// A modal that displays pricing plans and handles checkout
/// Used as a paywall for premium templates
class PricingModal extends ConsumerStatefulWidget {
  const PricingModal({super.key});

  @override
  ConsumerState<PricingModal> createState() => _PricingModalState();
}

class _PricingModalState extends ConsumerState<PricingModal> {
  // Selected plan index (default to yearly - recommended)
  int _selectedPlanIndex = 1;
  
  // Email for checkout
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch subscription state for loading
    final subscriptionState = ref.watch(subscriptionProvider);
    
    // Get screen size
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Container(
      height: screenHeight * 0.85,
      decoration: const BoxDecoration(
        gradient: AppColors.deepSpaceGradient,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            children: [
              // Drag handle
              _buildDragHandle(),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      // Header
                      FadeInDown(
                        duration: const Duration(milliseconds: 500),
                        child: _buildHeader(),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Pricing cards
                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        duration: const Duration(milliseconds: 500),
                        child: _buildPricingCards(),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Email input
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        duration: const Duration(milliseconds: 500),
                        child: _buildEmailInput(),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Checkout button
                      FadeInUp(
                        delay: const Duration(milliseconds: 600),
                        duration: const Duration(milliseconds: 500),
                        child: _buildCheckoutButton(subscriptionState),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Trust badges
                      FadeInUp(
                        delay: const Duration(milliseconds: 800),
                        duration: const Duration(milliseconds: 500),
                        child: _buildTrustBadges(),
                      ),
                      
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the drag handle at the top
  Widget _buildDragHandle() {
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 8),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.glassBorder,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  /// Builds the header section
  Widget _buildHeader() {
    return Column(
      children: [
        // Pro badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: AppColors.accentGradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Iconsax.crown_1, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                'UPGRADE TO PRO',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Title
        Text(
          'Unlock Premium Templates',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Subtitle
        Text(
          'Get access to SaaS Boilerplate, AI Agent Swarm, and more advanced architectures',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Builds the pricing cards
  Widget _buildPricingCards() {
    final plans = PricingPlans.paid;
    
    return Row(
      children: plans.asMap().entries.map((entry) {
        final index = entry.key;
        final plan = entry.value;
        final isSelected = _selectedPlanIndex == index;
        
        return Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedPlanIndex = index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                left: index == 0 ? 0 : 6,
                right: index == plans.length - 1 ? 0 : 6,
              ),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: isSelected ? AppColors.accentGradient : null,
                color: isSelected ? null : AppColors.glassFill,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected 
                      ? AppColors.electricCyan 
                      : AppColors.glassBorder,
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected ? AppColors.cyanGlowSubtle : null,
              ),
              child: Column(
                children: [
                  // Recommended badge
                  if (plan.isRecommended)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'BEST VALUE',
                        style: GoogleFonts.inter(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 24),
                  
                  // Plan name
                  Text(
                    plan.name,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '\$',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isSelected 
                              ? Colors.white.withOpacity(0.8) 
                              : AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        plan.price.toInt().toString(),
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : AppColors.electricCyan,
                        ),
                      ),
                    ],
                  ),
                  
                  // Period
                  Text(
                    '/${plan.period}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: isSelected 
                          ? Colors.white.withOpacity(0.7) 
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Builds the email input field
  Widget _buildEmailInput() {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        controller: _emailController,
        keyboardType: TextInputType.emailAddress,
        style: GoogleFonts.inter(
          color: AppColors.textPrimary,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: 'Enter your email',
          hintStyle: GoogleFonts.inter(
            color: AppColors.textSecondary.withOpacity(0.5),
          ),
          prefixIcon: Icon(
            Iconsax.sms,
            color: AppColors.textSecondary,
            size: 20,
          ),
        ),
      ),
    );
  }

  /// Builds the checkout button
  Widget _buildCheckoutButton(SubscriptionState subscriptionState) {
    final selectedPlan = PricingPlans.paid[_selectedPlanIndex];
    final isLoading = subscriptionState.isLoading;
    
    return GestureDetector(
      onTap: isLoading ? null : () => _handleCheckout(selectedPlan),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isLoading ? null : AppColors.shinyButtonGradient,
          color: isLoading ? AppColors.textSecondary.withOpacity(0.3) : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isLoading ? null : [
            BoxShadow(
              color: AppColors.electricCyan.withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.textPrimary,
                  ),
                ),
              )
            else
              const Icon(Iconsax.card, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(
              isLoading 
                  ? 'Processing...' 
                  : 'Get ${selectedPlan.name} - \$${selectedPlan.price.toInt()}',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the trust badges
  Widget _buildTrustBadges() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildTrustBadge(Iconsax.shield_tick, 'Secure'),
        const SizedBox(width: 24),
        _buildTrustBadge(Iconsax.refresh, '30-day refund'),
        const SizedBox(width: 24),
        _buildTrustBadge(Iconsax.card, 'Cancel anytime'),
      ],
    );
  }

  Widget _buildTrustBadge(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 14),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Handles the checkout process
  Future<void> _handleCheckout(PricingPlan plan) async {
    HapticFeedback.mediumImpact();
    
    final email = _emailController.text.trim();
    
    // Validate email
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter a valid email address',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }
    
    // Initiate checkout
    await ref.read(subscriptionProvider.notifier).checkout(
      plan,
      email: email,
    );
    
    // Close modal after checkout initiated
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}

/// A paywall widget that wraps premium content
/// Shows pricing modal if user doesn't have access
class Paywall extends ConsumerWidget {
  /// The premium template ID to check access for
  final String templateId;
  
  /// The child widget to show if user has access
  final Widget child;
  
  /// Optional custom locked widget
  final Widget? lockedWidget;

  const Paywall({
    super.key,
    required this.templateId,
    required this.child,
    this.lockedWidget,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionState = ref.watch(subscriptionProvider);
    
    // Check if user has access
    if (subscriptionState.canAccessTemplate(templateId)) {
      return child;
    }
    
    // Show locked state or custom widget
    return lockedWidget ?? _buildLockedWidget(context);
  }

  Widget _buildLockedWidget(BuildContext context) {
    return GestureDetector(
      onTap: () => showPricingModal(context),
      child: GlassContainer(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lock icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.lock_1,
                color: Colors.white,
                size: 28,
              ),
            ),
            
            const SizedBox(height: 16),
            
            Text(
              'Pro Template',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              'Upgrade to unlock this premium architecture',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Unlock button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.shinyButtonGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Iconsax.crown_1, color: Colors.white, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Unlock Pro',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
