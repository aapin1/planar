import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:spec_architect/core/theme/app_colors.dart';

/// A button that "breathes" (scales up/down slightly) for user interaction
class BreathingActionButton extends StatelessWidget {
  /// The size of the button
  final double size;
  
  /// The icon to display
  final IconData icon;
  
  /// The icon size
  final double iconSize;
  
  /// The callback when the button is pressed
  final VoidCallback onPressed;
  
  /// Whether the button is active
  final bool isActive;
  
  /// Creates a new [BreathingActionButton] instance
  const BreathingActionButton({
    super.key,
    this.size = 80,
    this.icon = Iconsax.microphone_2,
    this.iconSize = 32,
    required this.onPressed,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    // Create the button with the breathing animation
    return GestureDetector(
      onTap: isActive ? onPressed : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          // Create a circular shape
          shape: BoxShape.circle,
          // Apply a gradient background
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isActive
                ? [AppColors.electricCyan, AppColors.neonPurple]
                : [Colors.grey.shade700, Colors.grey.shade900],
          ),
          // Add a shadow for depth
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.electricCyan.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: AppColors.neonPurple.withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        // Center the icon
        child: Center(
          child: Icon(
            icon,
            size: iconSize,
            color: Colors.white,
          ),
        ),
      )
          // Apply the breathing animation
          .animate(
            // Only animate if the button is active
            onPlay: (controller) => isActive ? controller.repeat() : controller.stop(),
          )
          // Scale up and down slightly
          .scale(
            duration: const Duration(seconds: 2),
            begin: const Offset(1, 1),
            end: const Offset(1.05, 1.05),
            // Use an ease-in-out curve for smooth animation
            curve: Curves.easeInOut,
          )
          // Reverse the animation to create a breathing effect
          .then()
          .scale(
            duration: const Duration(seconds: 2),
            begin: const Offset(1.05, 1.05),
            end: const Offset(1, 1),
            curve: Curves.easeInOut,
          ),
    );
  }
}
