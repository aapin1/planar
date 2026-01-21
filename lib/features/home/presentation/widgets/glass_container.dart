import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:spec_architect/core/theme/app_colors.dart';

/// A container with a glassmorphism effect
/// Uses the Deep Space Glassmorphism design system
class GlassContainer extends StatelessWidget {
  /// The child widget to display inside the glass container
  final Widget child;
  
  /// The border radius of the container (default: 16px as per design system)
  final BorderRadius borderRadius;
  
  /// The blur intensity (default: 10 sigma as per design system)
  final double blur;
  
  /// The opacity of the background fill (default: 0.03 as per design system)
  final double opacity;
  
  /// The border color (default: 10% white as per design system)
  final Color? borderColor;
  
  /// The border width (default: 1px as per design system)
  final double borderWidth;
  
  /// The padding around the child
  final EdgeInsetsGeometry padding;
  
  /// Optional box shadows for glow effects
  final List<BoxShadow>? boxShadow;
  
  /// Optional width constraint
  final double? width;
  
  /// Optional height constraint
  final double? height;
  
  /// Optional margin around the container
  final EdgeInsetsGeometry? margin;
  
  /// Creates a new [GlassContainer] instance with Deep Space Glassmorphism styling
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.blur = 10,
    this.opacity = 0.03,
    this.borderColor,
    this.borderWidth = 1.0,
    this.padding = const EdgeInsets.all(16),
    this.boxShadow,
    this.width,
    this.height,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    // Determine the border color (use provided or default glass border)
    final effectiveBorderColor = borderColor ?? AppColors.glassBorder;
    
    // Create the container with the glassmorphism effect
    return Container(
      // Apply margin if provided
      margin: margin,
      // Apply width and height constraints if provided
      width: width,
      height: height,
      // Apply box shadow for glow effects
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: boxShadow,
      ),
      child: ClipRRect(
        // Apply the border radius to the container
        borderRadius: borderRadius,
        child: BackdropFilter(
          // Apply the blur effect to the background
          filter: ImageFilter.blur(
            sigmaX: blur, 
            sigmaY: blur,
          ),
          child: Container(
            // Apply padding to the child
            padding: padding,
            // Apply decoration to the container
            decoration: BoxDecoration(
              // Apply border radius
              borderRadius: borderRadius,
              // Apply the glass border
              border: Border.all(
                color: effectiveBorderColor,
                width: borderWidth,
              ),
              // Apply the glass fill color with opacity
              color: Colors.white.withOpacity(opacity),
            ),
            // Add the child widget
            child: child,
          ),
        ),
      ),
    );
  }
}
