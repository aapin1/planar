import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/domain/conversation_state.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';

/// Shows the tech info modal as a dialog
/// Displays the "Why", Pros vs Cons, and Cost Factor for a tech option
Future<void> showTechInfoModal(
  BuildContext context,
  ClarificationOption option,
) {
  HapticFeedback.lightImpact();
  
  return showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.7),
    builder: (context) => TechInfoModal(option: option),
  );
}

/// A modal that displays detailed info about a tech option
/// Part of the "Educated Selection" feature
class TechInfoModal extends StatelessWidget {
  /// The tech option to display info for
  final ClarificationOption option;

  const TechInfoModal({
    super.key,
    required this.option,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              color: AppColors.cardBackground.withOpacity(0.95),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.glassBorder,
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with icon and title
                _buildHeader(context),
                
                // Content
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // The "Why" - description pitch
                      if (option.description != null) ...[
                        _buildWhySection(),
                        const SizedBox(height: 20),
                      ],
                      
                      // Pros vs Cons
                      if (option.pros.isNotEmpty || option.cons.isNotEmpty) ...[
                        _buildProsConsSection(),
                        const SizedBox(height: 20),
                      ],
                      
                      // Cost Factor
                      if (option.pricingTier != null) ...[
                        _buildCostSection(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the header with icon, title, and close button
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.electricCyan.withOpacity(0.1),
            AppColors.neonPurple.withOpacity(0.1),
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: AppColors.glassBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Tech icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppColors.accentGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getIcon(option.iconKey),
              color: Colors.white,
              size: 24,
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  option.label,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tech Details',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // Close button
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.glassFill,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Iconsax.close_circle,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the "Why" section with the description pitch
  Widget _buildWhySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section label
        Row(
          children: [
            Icon(
              Iconsax.lamp_on,
              color: AppColors.electricCyan,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              'THE WHY',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.electricCyan,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        // Description text
        Text(
          option.description!,
          style: GoogleFonts.inter(
            fontSize: 15,
            color: AppColors.textPrimary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  /// Builds the Pros vs Cons section
  Widget _buildProsConsSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Pros column
        if (option.pros.isNotEmpty)
          Expanded(
            child: _buildProConColumn(
              title: 'PROS',
              items: option.pros,
              icon: Iconsax.tick_circle,
              color: AppColors.success,
            ),
          ),
        
        if (option.pros.isNotEmpty && option.cons.isNotEmpty)
          const SizedBox(width: 16),
        
        // Cons column
        if (option.cons.isNotEmpty)
          Expanded(
            child: _buildProConColumn(
              title: 'CONS',
              items: option.cons,
              icon: Iconsax.close_circle,
              color: AppColors.error,
            ),
          ),
      ],
    );
  }

  /// Builds a single Pro or Con column
  Widget _buildProConColumn({
    required String title,
    required List<String> items,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section label
        Row(
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 8),
        
        // Items list
        ...items.map((item) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.only(top: 7, right: 8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(
                child: Text(
                  item,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  /// Builds the Cost Factor section
  Widget _buildCostSection() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          // Dollar icon
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.neonPurple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Iconsax.dollar_circle,
              color: AppColors.neonPurple,
              size: 20,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Cost info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COST FACTOR',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.neonPurple,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  option.pricingTier!,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Maps iconKey to actual icon
  IconData _getIcon(String? iconKey) {
    switch (iconKey) {
      case 'database':
        return Iconsax.data;
      case 'flame':
        return Iconsax.flash_1;
      case 'smartphone':
        return Iconsax.mobile;
      case 'palette':
        return Iconsax.colorfilter;
      case 'paintbrush':
        return Iconsax.brush_1;
      case 'mail':
        return Iconsax.sms;
      case 'users':
        return Iconsax.people;
      case 'wand':
        return Iconsax.magic_star;
      case 'unlock':
        return Iconsax.unlock;
      default:
        return Iconsax.setting_2;
    }
  }
}
