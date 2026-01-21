import 'dart:ui';
import 'package:flutter/material.dart';

/// Contains all the colors used in the application
/// Deep Space Glassmorphism Design System
class AppColors {
  // ============================================
  // BACKGROUND COLORS - Deep Space Theme
  // ============================================
  
  // Primary void color (top-left of gradient)
  static const Color void_ = Color(0xFF050511);
  
  // Deep navy color (bottom-right of gradient)
  static const Color deepNavy = Color(0xFF0B0B19);
  
  // Legacy aliases for compatibility
  static const Color deepMidnightBlue = Color(0xFF050511);
  static const Color voidBlack = Color(0xFF000000);
  
  // ============================================
  // ACCENT COLORS - Neon Glow Effects
  // ============================================
  
  // Primary accent - Cyan glow
  static const Color electricCyan = Color(0xFF00F0FF);
  
  // Secondary accent - Violet/Purple
  static const Color neonPurple = Color(0xFFBC13FE);
  
  // Accent gradient for buttons and highlights
  static const Color accentBlue = Color(0xFF0066FF);
  
  // ============================================
  // GLASSMORPHISM COLORS
  // ============================================
  
  // Glass container fill (3% white opacity)
  static Color get glassFill => Colors.white.withOpacity(0.03);
  
  // Glass border (10% white opacity)
  static Color get glassBorder => Colors.white.withOpacity(0.1);
  
  // Glass blur sigma values
  static const double glassBlurSigma = 10.0;
  
  // Glass border radius
  static const double glassBorderRadius = 16.0;
  
  // Surface colors with opacity for glassmorphism
  static const Color surfaceLight = Color(0x1AFFFFFF); // 10% white
  static const Color surfaceLighter = Color(0x0DFFFFFF); // 5% white
  
  // ============================================
  // BACKGROUND COLORS FOR CONTAINERS
  // ============================================
  
  // Card background (dark)
  static const Color cardBackground = Color(0xFF121212);
  
  // Code/terminal background (darker)
  static const Color codeBackground = Color(0xFF0A0A0A);
  
  // Editor background with opacity
  static Color get editorBackground => Colors.black.withOpacity(0.3);
  
  // Terminal green for folder structure
  static const Color terminalGreen = Color(0xFF00FF00);
  
  // ============================================
  // TEXT COLORS
  // ============================================
  
  // Primary text - pure white
  static const Color textPrimary = Colors.white;
  
  // Secondary text - muted gray-blue
  static const Color textSecondary = Color(0xFFA0A0B0);
  
  // Tertiary text - more muted
  static const Color textTertiary = Color(0x99FFFFFF); // 60% white
  
  // ============================================
  // STATUS COLORS
  // ============================================
  
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFFF5252);
  static const Color warning = Color(0xFFFFB74D);
  static const Color info = Color(0xFF2196F3);
  
  // ============================================
  // GRADIENTS
  // ============================================
  
  // Main background gradient (Deep Space)
  static const Gradient deepSpaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [void_, deepNavy],
  );
  
  // Legacy primary gradient
  static final Gradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deepMidnightBlue, voidBlack],
  );
  
  // Accent gradient (Cyan to Purple)
  static const Gradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricCyan, neonPurple],
  );
  
  // Shiny button gradient (Cyan to Blue)
  static const Gradient shinyButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricCyan, accentBlue],
  );
  
  // ============================================
  // BOX SHADOWS FOR GLOW EFFECTS
  // ============================================
  
  // Cyan glow shadow for mic button when listening
  static List<BoxShadow> get cyanGlow => [
    BoxShadow(
      color: electricCyan.withOpacity(0.6),
      blurRadius: 20,
      spreadRadius: 5,
    ),
    BoxShadow(
      color: electricCyan.withOpacity(0.3),
      blurRadius: 40,
      spreadRadius: 10,
    ),
  ];
  
  // Subtle cyan glow for focused inputs
  static List<BoxShadow> get cyanGlowSubtle => [
    BoxShadow(
      color: electricCyan.withOpacity(0.3),
      blurRadius: 8,
      spreadRadius: 1,
    ),
  ];
  
  // Purple glow shadow
  static List<BoxShadow> get purpleGlow => [
    BoxShadow(
      color: neonPurple.withOpacity(0.5),
      blurRadius: 15,
      spreadRadius: 3,
    ),
  ];
}
