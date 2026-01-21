import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:animate_do/animate_do.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';
import 'package:spec_architect/features/credits/presentation/refill_modal.dart';

/// A full-screen overlay shown when user has no credits
/// Blocks access to generation and prompts them to purchase credits
class NoCreditsScreen extends ConsumerWidget {
  const NoCreditsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // Use the same background as the main app
      backgroundColor: Colors.transparent,
      body: Container(
        // Full screen gradient background
        decoration: const BoxDecoration(
          gradient: AppColors.deepSpaceGradient,
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated lightning bolt icon with empty state
                  FadeInDown(
                    duration: const Duration(milliseconds: 600),
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        // Red-tinted glass container to indicate empty/error state
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(60),
                        border: Border.all(
                          color: AppColors.error.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Iconsax.flash_slash,
                          size: 56,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Title - "Out of Charges"
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 600),
                    child: Text(
                      'Out of Charges',
                      style: GoogleFonts.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Subtitle explaining the situation
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    duration: const Duration(milliseconds: 600),
                    child: Text(
                      'You\'ve used all your Planar Charges.\nRefill to continue generating app architectures.',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  
                  const SizedBox(height: 48),
                  
                  // Pricing cards preview
                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    duration: const Duration(milliseconds: 600),
                    child: _buildPricingPreview(),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // CTA Button - "Get More Charges"
                  FadeInUp(
                    delay: const Duration(milliseconds: 800),
                    duration: const Duration(milliseconds: 600),
                    child: _buildRefillButton(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a preview of the pricing options
  Widget _buildPricingPreview() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Standard pack preview
        _buildPricingCard(
          credits: 5,
          price: 5,
          pricePerCredit: '\$1.00',
          isBestValue: false,
        ),
        
        const SizedBox(width: 16),
        
        // Value pack preview (highlighted)
        _buildPricingCard(
          credits: 12,
          price: 10,
          pricePerCredit: '\$0.83',
          isBestValue: true,
        ),
      ],
    );
  }

  /// Builds a single pricing card
  Widget _buildPricingCard({
    required int credits,
    required int price,
    required String pricePerCredit,
    required bool isBestValue,
  }) {
    return GlassContainer(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          // Best value badge
          if (isBestValue)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'BEST VALUE',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          
          // Credits count with lightning icon
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Iconsax.flash_1,
                color: AppColors.electricCyan,
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                '$credits',
                style: GoogleFonts.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 4),
          
          // Price
          Text(
            '\$$price',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.electricCyan,
            ),
          ),
          
          const SizedBox(height: 4),
          
          // Price per credit
          Text(
            '$pricePerCredit/app',
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the refill CTA button
  Widget _buildRefillButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Provide haptic feedback
        HapticFeedback.mediumImpact();
        // Show the refill modal
        showRefillModal(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
        decoration: BoxDecoration(
          // Shiny gradient button
          gradient: AppColors.shinyButtonGradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.electricCyan.withOpacity(0.4),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Iconsax.flash_1,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              'Get More Charges',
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
}
