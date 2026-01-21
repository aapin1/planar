import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/credits/domain/credits_provider.dart';
import 'package:spec_architect/features/credits/presentation/refill_modal.dart';

/// A compact credit counter widget for the navbar
/// Shows current balance with a lightning bolt icon (⚡️)
/// Tapping opens the refill modal
class CreditCounter extends ConsumerWidget {
  const CreditCounter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the credits state
    final creditsState = ref.watch(creditsProvider);
    
    // Determine the color based on balance
    final Color balanceColor;
    if (creditsState.isOutOfCredits) {
      balanceColor = AppColors.error;
    } else if (creditsState.isLowBalance) {
      balanceColor = Colors.orange;
    } else {
      balanceColor = AppColors.electricCyan;
    }
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        showRefillModal(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.glassFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: balanceColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Lightning bolt icon
            Icon(
              Iconsax.flash_1,
              color: balanceColor,
              size: 16,
            ),
            
            const SizedBox(width: 6),
            
            // Credit balance
            Text(
              '${creditsState.balance}',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: balanceColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A larger credit display for the refill modal header
class CreditBalanceDisplay extends ConsumerWidget {
  const CreditBalanceDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final creditsState = ref.watch(creditsProvider);
    
    return Column(
      children: [
        // Large balance number
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Iconsax.flash_1,
              color: AppColors.electricCyan,
              size: 32,
            ),
            const SizedBox(width: 8),
            Text(
              '${creditsState.balance}',
              style: GoogleFonts.inter(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 4),
        
        // Label
        Text(
          creditsState.balance == 1 ? 'Planar Charge' : 'Planar Charges',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        
        // Low balance warning
        if (creditsState.isOutOfCredits) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.error.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Iconsax.warning_2,
                  color: AppColors.error,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  'Out of charges! Refill to continue.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        ] else if (creditsState.isLowBalance) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.orange.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Iconsax.info_circle,
                  color: Colors.orange,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  'Low balance - consider refilling',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
