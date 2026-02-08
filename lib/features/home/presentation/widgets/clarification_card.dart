import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:animate_do/animate_do.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/domain/conversation_state.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';
import 'package:spec_architect/features/home/presentation/widgets/tech_info_popover.dart';

/// A card that displays a clarification question with selectable option badges
/// Part of the "Interrogation Loop" feature - renders questions as clickable badges
class ClarificationCard extends StatelessWidget {
  /// The clarification question to display
  final ClarificationQuestion question;
  
  /// Callback when an option is selected
  final void Function(ClarificationOption option) onOptionSelected;
  
  /// Animation delay for staggered entrance
  final Duration animationDelay;

  const ClarificationCard({
    super.key,
    required this.question,
    required this.onOptionSelected,
    this.animationDelay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      delay: animationDelay,
      duration: const Duration(milliseconds: 500),
      child: GlassContainer(
        padding: const EdgeInsets.all(24),
        margin: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question category badge
            _buildCategoryBadge(),
            
            const SizedBox(height: 12),
            
            // Question text
            Text(
              question.question,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Option badges - rendered as clickable chips with info buttons
            Builder(
              builder: (context) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: question.options.asMap().entries.map((entry) {
                  final index = entry.key;
                  final option = entry.value;
                  return FadeInRight(
                    delay: Duration(milliseconds: 100 * index),
                    duration: const Duration(milliseconds: 400),
                    child: _buildOptionBadge(option, context),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the category badge (e.g., "BACKEND", "STYLING")
  Widget _buildCategoryBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.electricCyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.electricCyan.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        question.category.toUpperCase(),
        style: GoogleFonts.jetBrainsMono(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.electricCyan,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  /// Builds a selectable option badge with info button for "Educated Selection"
  Widget _buildOptionBadge(ClarificationOption option, BuildContext context) {
    final isSelected = question.selectedOption?.id == option.id;
    
    // Check if this option has detailed info (pros/cons/pricing)
    final hasDetailedInfo = option.pros.isNotEmpty || 
        option.cons.isNotEmpty || 
        option.pricingTier != null;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        // Gradient background when selected, glass when not
        gradient: isSelected ? AppColors.accentGradient : null,
        color: isSelected ? null : AppColors.glassFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected 
              ? AppColors.electricCyan 
              : AppColors.glassBorder,
          width: isSelected ? 2 : 1,
        ),
        // Glow effect when selected
        boxShadow: isSelected ? AppColors.cyanGlowSubtle : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main tappable area for selection
          GestureDetector(
            onTap: () async {
              // Haptic feedback for selection
              HapticFeedback.mediumImpact();
              await _handleOptionTap(option, context);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon based on iconKey
                _buildOptionIcon(option.iconKey, isSelected),
                
                const SizedBox(width: 10),
                
                // Option label only (description removed for cleaner look)
                Text(
                  option.label,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          
          // Show key icon if requires secrets
          if (option.requiresSecrets) ...[
            const SizedBox(width: 8),
            Icon(
              Iconsax.key,
              size: 14,
              color: isSelected 
                  ? Colors.white.withOpacity(0.8) 
                  : AppColors.neonPurple,
            ),
          ],
          
          // Info button for "Educated Selection" - shows pros/cons/pricing
          if (hasDetailedInfo) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                // Open the tech info modal
                showTechInfoModal(context, option);
              },
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isSelected 
                      ? Colors.white.withOpacity(0.2) 
                      : AppColors.glassFill,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isSelected 
                        ? Colors.white.withOpacity(0.3) 
                        : AppColors.glassBorder,
                    width: 1,
                  ),
                ),
                child: Icon(
                  Iconsax.info_circle,
                  size: 14,
                  color: isSelected 
                      ? Colors.white 
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Maps iconKey to actual icon widget
  Widget _buildOptionIcon(String? iconKey, bool isSelected) {
    final color = isSelected ? Colors.white : AppColors.electricCyan;
    const size = 20.0;
    
    // Map icon keys to Iconsax icons
    switch (iconKey) {
      case 'database':
        return Icon(Iconsax.data, color: color, size: size);
      case 'flame':
        return Icon(Iconsax.flash_1, color: color, size: size);
      case 'smartphone':
        return Icon(Iconsax.mobile, color: color, size: size);
      case 'palette':
        return Icon(Iconsax.colorfilter, color: color, size: size);
      case 'paintbrush':
        return Icon(Iconsax.brush_1, color: color, size: size);
      case 'mail':
        return Icon(Iconsax.sms, color: color, size: size);
      case 'users':
        return Icon(Iconsax.people, color: color, size: size);
      case 'wand':
        return Icon(Iconsax.magic_star, color: color, size: size);
      case 'unlock':
        return Icon(Iconsax.unlock, color: color, size: size);
      case 'x':
        return Icon(Iconsax.close_circle, color: color, size: size);
      default:
        return Icon(Iconsax.setting_2, color: color, size: size);
    }
  }

  Future<void> _handleOptionTap(ClarificationOption option, BuildContext context) async {
    final isOther = option.id.toLowerCase() == 'other';
    if (!isOther) {
      onOptionSelected(option);
      return;
    }

    final controller = TextEditingController();
    final response = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.deepMidnightBlue,
          title: Text(
            'Other',
            style: GoogleFonts.inter(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: TextField(
            controller: controller,
            minLines: 3,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            keyboardType: TextInputType.multiline,
            style: GoogleFonts.inter(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Type your answer...',
              hintStyle: GoogleFonts.inter(
                color: AppColors.textSecondary,
              ),
              enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.glassBorder),
              ),
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.electricCyan),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty) {
                  return;
                }
                Navigator.of(dialogContext).pop(text);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricCyan,
                foregroundColor: Colors.black,
              ),
              child: Text(
                'Use response',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    final trimmed = response?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return;
    }

    final shortLabel = trimmed.length > 40 ? '${trimmed.substring(0, 40)}...' : trimmed;
    onOptionSelected(
      ClarificationOption(
        id: 'other',
        label: 'Other: $shortLabel',
        value: trimmed,
      ),
    );
  }
}

/// A widget that displays the Secrets Wizard step for collecting API keys
/// Part of the "Secrets Wizard" feature
class SecretsWizardCard extends StatefulWidget {
  /// The secret key to collect
  final SecretKey secret;
  
  /// Callback when the secret is provided
  final void Function(String value) onSecretProvided;
  
  /// Callback when the user wants to skip this secret
  final VoidCallback onSkip;

  const SecretsWizardCard({
    super.key,
    required this.secret,
    required this.onSecretProvided,
    required this.onSkip,
  });

  @override
  State<SecretsWizardCard> createState() => _SecretsWizardCardState();
}

class _SecretsWizardCardState extends State<SecretsWizardCard> {
  // Controller for the secret input field
  final TextEditingController _controller = TextEditingController();
  
  // Track if the input is focused
  bool _isFocused = false;
  
  // Track if the secret is visible (for toggle)
  bool _isVisible = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      child: GlassContainer(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with key icon
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppColors.accentGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Iconsax.key,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.secret.name,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.secret.envVarName,
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 12,
                          color: AppColors.electricCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.codeBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.glassBorder,
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Iconsax.info_circle,
                    color: AppColors.electricCyan,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.secret.instructions,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Dashboard link if available
            if (widget.secret.dashboardUrl != null) ...[
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  // TODO: Open URL in browser
                  HapticFeedback.lightImpact();
                },
                child: Row(
                  children: [
                    Icon(
                      Iconsax.export_1,
                      color: AppColors.electricCyan,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Open Dashboard',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.electricCyan,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 20),
            
            // Secret input field
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: _isFocused ? AppColors.cyanGlowSubtle : null,
              ),
              child: Focus(
                onFocusChange: (focused) {
                  setState(() => _isFocused = focused);
                },
                child: TextField(
                  controller: _controller,
                  obscureText: !_isVisible,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Paste your key here...',
                    hintStyle: GoogleFonts.inter(
                      color: AppColors.textSecondary.withOpacity(0.5),
                    ),
                    filled: true,
                    fillColor: AppColors.glassFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.glassBorder,
                        width: 1,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.glassBorder,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: AppColors.electricCyan.withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isVisible ? Iconsax.eye_slash : Iconsax.eye,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() => _isVisible = !_isVisible);
                      },
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Action buttons
            Row(
              children: [
                // Skip button
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      widget.onSkip();
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.glassFill,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.glassBorder,
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Skip for Now',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Save button
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: () {
                      if (_controller.text.trim().isNotEmpty) {
                        HapticFeedback.mediumImpact();
                        widget.onSecretProvided(_controller.text.trim());
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: AppColors.shinyButtonGradient,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.electricCyan.withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Iconsax.tick_circle,
                              color: Colors.white,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Save & Continue',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
