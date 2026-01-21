import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import 'package:spec_architect/core/theme/app_colors.dart';

/// A button to copy text to clipboard with animation feedback
class CopyButton extends StatefulWidget {
  /// The text to copy
  final String text;
  
  /// The size of the button
  final double size;
  
  /// Creates a new [CopyButton] instance
  const CopyButton({
    super.key,
    required this.text,
    this.size = 56,
  });

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  // Whether the text has been copied
  bool _copied = false;
  
  @override
  Widget build(BuildContext context) {
    // Create the button with animation
    return GestureDetector(
      onTap: _handleCopy,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          // Create a circular shape
          shape: BoxShape.circle,
          // Apply a gradient background
          gradient: AppColors.accentGradient,
          // Add a shadow for depth
          boxShadow: [
            BoxShadow(
              color: AppColors.electricCyan.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: AppColors.neonPurple.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        // Center the icon
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            // Switch between copy and check icons based on copied state
            child: Icon(
              _copied ? Iconsax.tick_circle : Iconsax.copy,
              key: ValueKey<bool>(_copied),
              size: widget.size * 0.5,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
  
  /// Handles the copy action
  void _handleCopy() async {
    // Copy the text to clipboard
    await Clipboard.setData(ClipboardData(text: widget.text));
    
    // Update the state to show the check icon
    setState(() {
      _copied = true;
    });
    
    // Reset the state after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });
    
    // Show a snackbar to confirm the copy
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        backgroundColor: AppColors.success,
        duration: Duration(seconds: 1),
      ),
    );
  }
}
