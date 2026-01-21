import 'package:flutter/material.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';

/// A chip to display a technology in the tech stack
class TechStackChip extends StatelessWidget {
  /// The label of the chip
  final String label;
  
  /// The icon to display
  final IconData? icon;
  
  /// Creates a new [TechStackChip] instance
  const TechStackChip({
    super.key,
    required this.label,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // Get the theme
    final theme = Theme.of(context);
    
    // Create the chip with a glassmorphism effect
    return GlassContainer(
      // Use a smaller border radius for the chip
      borderRadius: BorderRadius.circular(20),
      // Use minimal padding
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      // Add a border with the electric cyan color
      borderColor: AppColors.electricCyan.withOpacity(0.3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Add the icon if provided
          if (icon != null) ...[
            Icon(
              icon,
              size: 16,
              color: AppColors.electricCyan,
            ),
            const SizedBox(width: 6),
          ],
          
          // Add the label
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
