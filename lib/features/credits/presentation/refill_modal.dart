import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:animate_do/animate_do.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';
import 'package:spec_architect/features/credits/domain/credits_state.dart';
import 'package:spec_architect/features/credits/domain/credits_provider.dart';
import 'package:spec_architect/features/credits/presentation/credit_counter.dart';

/// Shows the refill modal as a bottom sheet
Future<void> showRefillModal(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const RefillModal(),
  );
}

/// A modal for purchasing credit packs
/// Simple "Pay-As-You-Go" model with one-time purchases
class RefillModal extends ConsumerStatefulWidget {
  const RefillModal({super.key});

  @override
  ConsumerState<RefillModal> createState() => _RefillModalState();
}

class _RefillModalState extends ConsumerState<RefillModal> {
  // Selected pack index (default to Value Pack - best value)
  int _selectedPackIndex = 1;
  
  // Email for checkout
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch credits state for loading
    final creditsState = ref.watch(creditsProvider);
    
    // Get screen size
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Container(
      height: screenHeight * 0.75,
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
                      // Header with current balance
                      FadeInDown(
                        duration: const Duration(milliseconds: 500),
                        child: _buildHeader(),
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Credit pack cards
                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        duration: const Duration(milliseconds: 500),
                        child: _buildPackCards(),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Email input
                      FadeInUp(
                        delay: const Duration(milliseconds: 400),
                        duration: const Duration(milliseconds: 500),
                        child: _buildEmailInput(),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Purchase button
                      FadeInUp(
                        delay: const Duration(milliseconds: 600),
                        duration: const Duration(milliseconds: 500),
                        child: _buildPurchaseButton(creditsState),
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

  /// Builds the header section with current balance
  Widget _buildHeader() {
    return Column(
      children: [
        // Current balance display
        const CreditBalanceDisplay(),
        
        const SizedBox(height: 24),
        
        // Title
        Text(
          'Refill Your Charges',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        
        const SizedBox(height: 8),
        
        // Subtitle
        Text(
          '1 charge = 1 full project generation',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Builds the credit pack cards
  Widget _buildPackCards() {
    final packs = CreditPacks.all;
    
    return Column(
      children: packs.asMap().entries.map((entry) {
        final index = entry.key;
        final pack = entry.value;
        final isSelected = _selectedPackIndex == index;
        
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedPackIndex = index);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 12),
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
            child: Row(
              children: [
                // Credits amount with icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? Colors.white.withOpacity(0.2) 
                        : AppColors.glassFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.flash_1,
                        color: isSelected ? Colors.white : AppColors.electricCyan,
                        size: 20,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${pack.credits}',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Pack details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            pack.name,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          if (pack.isBestValue) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? Colors.white.withOpacity(0.2) 
                                    : AppColors.success.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'BEST VALUE',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : AppColors.success,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${pack.pricePerCredit.toStringAsFixed(2)} per charge',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: isSelected 
                              ? Colors.white.withOpacity(0.8) 
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Price
                Text(
                  '\$${pack.price.toInt()}',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : AppColors.electricCyan,
                  ),
                ),
              ],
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
          hintText: 'Enter your email for receipt',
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

  /// Builds the purchase button
  Widget _buildPurchaseButton(CreditsState creditsState) {
    final selectedPack = CreditPacks.all[_selectedPackIndex];
    final isLoading = creditsState.isLoading;
    
    return GestureDetector(
      onTap: isLoading ? null : () => _handlePurchase(selectedPack),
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
              Icon(Iconsax.flash_1, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Text(
              isLoading 
                  ? 'Processing...' 
                  : 'Get ${selectedPack.credits} Charges - \$${selectedPack.price.toInt()}',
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
        _buildTrustBadge(Iconsax.card, 'One-time'),
        const SizedBox(width: 24),
        _buildTrustBadge(Iconsax.flash_1, 'Instant'),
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

  /// Handles the purchase process using secure Stripe Payment Sheet
  Future<void> _handlePurchase(CreditPack pack) async {
    HapticFeedback.mediumImpact();
    
    final email = _emailController.text.trim();
    
    // Validate email (optional but recommended for receipts)
    final emailToUse = email.isNotEmpty && email.contains('@') ? email : null;
    
    // Initiate secure purchase through backend
    final success = await ref.read(creditsProvider.notifier).purchasePack(
      pack,
      email: emailToUse,
    );
    
    if (mounted) {
      if (success) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Payment successful! ${pack.credits} charges added.',
              style: GoogleFonts.inter(color: Colors.white),
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        Navigator.of(context).pop();
      } else {
        // Payment was cancelled or failed - modal stays open
        // Error message is shown by the provider if there was an error
      }
    }
  }
}
