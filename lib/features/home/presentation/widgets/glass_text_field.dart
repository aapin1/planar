import 'package:flutter/material.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';

/// A text field with a glassmorphism effect
class GlassTextField extends StatelessWidget {
  /// The controller for the text field
  final TextEditingController controller;
  
  /// The hint text to display when the field is empty
  final String hintText;
  
  /// The maximum number of lines
  final int maxLines;
  
  /// The minimum number of lines
  final int minLines;
  
  /// The callback when the text changes
  final Function(String)? onChanged;
  
  /// The callback when the user submits the text
  final Function(String)? onSubmitted;
  
  /// Creates a new [GlassTextField] instance
  const GlassTextField({
    super.key,
    required this.controller,
    this.hintText = 'Enter your text',
    this.maxLines = 5,
    this.minLines = 1,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    // Get the theme from the context
    final theme = Theme.of(context);
    
    // Create the text field with the glassmorphism effect
    return GlassContainer(
      // Use a higher opacity for better readability
      opacity: 0.15,
      // Use a smaller border radius for the text field
      borderRadius: BorderRadius.circular(12),
      // Add a border with the electric cyan color
      borderColor: AppColors.electricCyan.withOpacity(0.3),
      // Use minimal padding as the TextField has its own padding
      padding: EdgeInsets.zero,
      child: TextField(
        // Set the controller
        controller: controller,
        // Set the style for the text
        style: theme.textTheme.bodyLarge?.copyWith(
          color: AppColors.textPrimary,
        ),
        // Set the maximum and minimum number of lines
        maxLines: maxLines,
        minLines: minLines,
        // Set the cursor color
        cursorColor: AppColors.electricCyan,
        // Set the decoration for the text field
        decoration: InputDecoration(
          // Set the hint text
          hintText: hintText,
          // Set the hint style
          hintStyle: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textTertiary,
          ),
          // Remove the default border
          border: InputBorder.none,
          // Remove the focus border
          focusedBorder: InputBorder.none,
          // Remove the error border
          errorBorder: InputBorder.none,
          // Remove the disabled border
          disabledBorder: InputBorder.none,
          // Remove the enabled border
          enabledBorder: InputBorder.none,
          // Add padding inside the text field
          contentPadding: const EdgeInsets.all(16),
        ),
        // Set the callback when the text changes
        onChanged: onChanged,
        // Set the callback when the user submits the text
        onSubmitted: onSubmitted,
      ),
    );
  }
}
