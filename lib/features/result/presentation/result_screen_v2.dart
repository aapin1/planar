import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:animate_do/animate_do.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';

/// The Output Dashboard - "Mission Control" style result screen
/// Features: Split view, glass panels, tabbed code view, copy functionality
class ResultScreenV2 extends ConsumerStatefulWidget {
  /// The generated specification data (JSON string or parsed object)
  final String specification;

  const ResultScreenV2({
    super.key,
    required this.specification,
  });

  @override
  ConsumerState<ResultScreenV2> createState() => _ResultScreenV2State();
}

class _ResultScreenV2State extends ConsumerState<ResultScreenV2>
    with SingleTickerProviderStateMixin {
  // Tab controller for the code view tabs
  late TabController _tabController;
  
  // Track which section was copied for visual feedback
  String? _copiedSection;
  
  // Parsed specification data
  late Map<String, dynamic> _specData;

  @override
  void initState() {
    super.initState();
    
    // Initialize tab controller with 3 tabs
    _tabController = TabController(length: 3, vsync: this);
    
    // Parse the specification data
    _parseSpecification();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Parses the specification string into structured data
  void _parseSpecification() {
    // For now, extract sections from the markdown-formatted response
    // In production, this would parse the JSON response from Claude
    _specData = _extractSpecSections(widget.specification);
  }

  /// Extracts sections from the specification text
  /// Updated to parse the new High-Density Implementation Protocol format
  Map<String, dynamic> _extractSpecSections(String spec) {
    // Extract project name from the first heading (# project_name)
    String projectName = 'generated_app';
    final projectMatch = RegExp(r'^# ([\w_]+)', multiLine: true).firstMatch(spec);
    if (projectMatch != null) {
      projectName = projectMatch.group(1) ?? 'generated_app';
    }
    
    // Extract tech stack from the "## Tech Stack" section
    final techStack = <String>[];
    final techStackMatch = RegExp(r'## Tech Stack\n([\s\S]*?)(?=\n<!--|\n---)', multiLine: true).firstMatch(spec);
    if (techStackMatch != null) {
      final techStackSection = techStackMatch.group(1) ?? '';
      // Parse each line starting with "- "
      final techLines = techStackSection.split('\n').where((line) => line.trim().startsWith('- '));
      for (final line in techLines) {
        final tech = line.trim().substring(2).trim();
        if (tech.isNotEmpty) {
          techStack.add(tech);
        }
      }
    }
    // Fallback if no tech stack found
    if (techStack.isEmpty) {
      techStack.addAll(['flutter', 'riverpod', 'go_router']);
    }
    
    // Extract tech_stack_reasoning JSON from embedded comment
    Map<String, dynamic> techStackReasoning = {};
    final reasoningMatch = RegExp(r'<!-- TECH_STACK_REASONING_JSON:(.+?):END_REASONING -->').firstMatch(spec);
    if (reasoningMatch != null) {
      try {
        techStackReasoning = jsonDecode(reasoningMatch.group(1) ?? '{}') as Map<String, dynamic>;
      } catch (e) {
        // Failed to parse reasoning JSON, use empty map
        techStackReasoning = {};
      }
    }
    
    // Extract .cursorrules content from the code block after "## .cursorrules"
    String cursorrules = '';
    final cursorrulesMatch = RegExp(r'## \.cursorrules[^\n]*\n+```[^\n]*\n([\s\S]*?)```', multiLine: true).firstMatch(spec);
    if (cursorrulesMatch != null) {
      cursorrules = cursorrulesMatch.group(1)?.trim() ?? '';
    }
    
    // Extract architecture.md content from the code block after "## architecture.md"
    String architecture = '';
    final architectureMatch = RegExp(r'## architecture\.md[^\n]*\n+```[^\n]*\n([\s\S]*?)```', multiLine: true).firstMatch(spec);
    if (architectureMatch != null) {
      architecture = architectureMatch.group(1)?.trim() ?? '';
    }
    
    // Extract Feature Implementation Guide (master prompt section)
    String masterPrompt = '';
    final masterPromptMatch = RegExp(r'## Feature Implementation Guide[^\n]*\n+([\s\S]*?)(?=\n---)', multiLine: true).firstMatch(spec);
    if (masterPromptMatch != null) {
      masterPrompt = masterPromptMatch.group(1)?.trim() ?? '';
    }
    // Fallback: use entire spec as master prompt if extraction failed
    if (masterPrompt.isEmpty) {
      masterPrompt = spec;
    }
    
    return {
      'project_name': projectName,
      'tech_stack': techStack,
      'tech_stack_reasoning': techStackReasoning,
      'cursorrules': cursorrules.isNotEmpty ? cursorrules : _getDefaultCursorRules(),
      'architecture': architecture.isNotEmpty ? architecture : _getDefaultArchitecture(projectName),
      'master_prompt': masterPrompt,
    };
  }
  
  /// Extracts a code block after a marker, before an end marker
  String? _extractCodeBlock(String spec, String startMarker, String endMarker) {
    try {
      final startIndex = spec.indexOf(startMarker);
      if (startIndex == -1) return null;
      
      // Find the opening ```
      final codeStart = spec.indexOf('```', startIndex);
      if (codeStart == -1) return null;
      
      // Skip past the ``` and any language identifier
      int contentStart = codeStart + 3;
      final newlineAfterBackticks = spec.indexOf('\n', contentStart);
      if (newlineAfterBackticks != -1 && newlineAfterBackticks < contentStart + 20) {
        contentStart = newlineAfterBackticks + 1;
      }
      
      // Find the closing ```
      final codeEnd = spec.indexOf('```', contentStart);
      if (codeEnd == -1) return null;
      
      return spec.substring(contentStart, codeEnd).trim();
    } catch (e) {
      return null;
    }
  }
  
  /// Default cursor rules if extraction fails
  String _getDefaultCursorRules() {
    return '''# .cursorrules - Development Rules

## Tech Stack
- Use Riverpod with Code Generation (@riverpod)
- Use GoRouter for navigation
- Use Either<Failure, Success> pattern from fpdart

## Code Style
- Use FlexColorScheme for theming
- Use Lucide Icons for iconography
- Organize imports alphabetically''';
  }
  
  /// Default architecture if extraction fails
  String _getDefaultArchitecture(String projectName) {
    return '''# $projectName Architecture

## Overview
Clean Architecture with feature-first folder structure.

## Layers
- Presentation: UI components and screens
- Domain: Business logic and entities
- Data: Repositories and data sources''';
  }

  /// Extracts a section between two markers
  String _extractSection(String spec, String startMarker, String endMarker) {
    try {
      final startIndex = spec.indexOf(startMarker);
      if (startIndex == -1) return 'Section not found';
      
      final contentStart = spec.indexOf('```', startIndex);
      if (contentStart == -1) return spec.substring(startIndex);
      
      final contentEnd = spec.indexOf('```', contentStart + 3);
      if (contentEnd == -1) return spec.substring(contentStart + 3);
      
      return spec.substring(contentStart + 3, contentEnd).trim();
    } catch (e) {
      return 'Error extracting section';
    }
  }

  /// Extracts the folder structure from the spec
  String _extractFolderStructure(String spec) {
    try {
      final startMarker = 'Folder Structure';
      final startIndex = spec.indexOf(startMarker);
      if (startIndex == -1) return 'lib/\n  src/\n    features/\n    core/';
      
      final codeStart = spec.indexOf('```', startIndex);
      if (codeStart == -1) return 'lib/\n  src/\n    features/\n    core/';
      
      final codeEnd = spec.indexOf('```', codeStart + 3);
      if (codeEnd == -1) return 'lib/\n  src/\n    features/\n    core/';
      
      return spec.substring(codeStart + 3, codeEnd).trim();
    } catch (e) {
      return 'lib/\n  src/\n    features/\n    core/';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for responsive layout
    final screenSize = MediaQuery.of(context).size;
    final isDesktop = screenSize.width > 1000;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        // Apply the Deep Space gradient background
        decoration: const BoxDecoration(
          gradient: AppColors.deepSpaceGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top navigation bar
              _buildTopBar(context),
              
              // Main content area
              Expanded(
                child: isDesktop
                    ? _buildDesktopLayout()
                    : _buildMobileLayout(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the top navigation bar with back button and title
  Widget _buildTopBar(BuildContext context) {
    return FadeInDown(
      duration: const Duration(milliseconds: 500),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Back button
                GestureDetector(
                  onTap: () => context.go(AppConstants.homeRoute),
                  child: GlassContainer(
                    padding: const EdgeInsets.all(12),
                    borderRadius: BorderRadius.circular(12),
                    child: const Icon(
                      Iconsax.arrow_left,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                  ),
                ),
                
                const SizedBox(width: 20),
                
                // Title
                Text(
                  'Architecture Blueprint',
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                
                const Spacer(),
                
                // Copy Master Prompt button
                _buildCopyAllButton(),
              ],
            ),
            
            // Helper text explaining what to do
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.electricCyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.electricCyan.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Iconsax.info_circle,
                    color: AppColors.electricCyan,
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Copy the Master Prompt and paste it directly into Windsurf or Cursor. '
                      'This prompt contains instructions for the AI to create all configuration files and generate your application in one continuous session.',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the Copy Master Prompt button (renamed from Copy All for clarity)
  Widget _buildCopyAllButton() {
    final isCopied = _copiedSection == 'all';
    
    return GestureDetector(
      onTap: () => _copyToClipboard('all', widget.specification),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: isCopied ? null : AppColors.shinyButtonGradient,
          color: isCopied ? AppColors.success : null,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: (isCopied ? AppColors.success : AppColors.electricCyan)
                  .withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isCopied ? Iconsax.tick_circle : Iconsax.document_copy,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              isCopied ? 'Copied to Clipboard!' : '📋 Copy Master Prompt',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the desktop split-view layout
  Widget _buildDesktopLayout() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Panel - Project Intel (30% width)
          FadeInLeft(
            duration: const Duration(milliseconds: 600),
            child: SizedBox(
              width: MediaQuery.of(context).size.width * 0.28,
              child: _buildProjectIntelPanel(),
            ),
          ),
          
          const SizedBox(width: 24),
          
          // Right Panel - The Blueprint (70% width)
          Expanded(
            child: FadeInRight(
              duration: const Duration(milliseconds: 600),
              child: _buildBlueprintPanel(),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the mobile stacked layout
  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Project Intel Panel
          FadeInUp(
            duration: const Duration(milliseconds: 500),
            child: _buildProjectIntelPanel(),
          ),
          
          const SizedBox(height: 24),
          
          // Blueprint Panel - needs fixed height for TabBarView to work in scroll
          FadeInUp(
            delay: const Duration(milliseconds: 200),
            duration: const Duration(milliseconds: 500),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.7,
              child: _buildBlueprintPanel(),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the left panel - Project Intel
  /// Updated to remove folder structure and add clickable tech stack chips
  Widget _buildProjectIntelPanel() {
    final projectName = _specData['project_name'] as String? ?? 'generated_app';
    final techStack = _specData['tech_stack'] as List<dynamic>? ?? [];
    final techStackReasoning = _specData['tech_stack_reasoning'] as Map<String, dynamic>? ?? {};

    return GlassContainer(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // Project Name - Huge text
          Text(
            projectName.replaceAll('_', ' ').toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.electricCyan,
              letterSpacing: 1,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            'Project Codename',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w300,
              color: AppColors.textSecondary,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Tech Stack Section
          Text(
            'TECH STACK',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              letterSpacing: 1.5,
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Helper text for clickable chips
          Text(
            'Tap any technology to see why it was chosen',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w300,
              color: AppColors.textSecondary.withOpacity(0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
          
          const SizedBox(height: 12),
          
          // Tech Stack Chips - now clickable with reasoning tooltips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: techStack.map((tech) => _buildClickableTechChip(
              tech.toString(),
              techStackReasoning,
            )).toList(),
          ),
        ],
        ),
      ),
    );
  }

  /// Builds a clickable tech stack chip that shows reasoning when tapped
  /// The reasoning comes from the AI's tech_stack_reasoning output
  Widget _buildClickableTechChip(String tech, Map<String, dynamic> reasoning) {
    // Normalize the tech name to match keys in reasoning map
    // Try exact match first, then lowercase, then with underscores
    String? reasoningText;
    final techLower = tech.toLowerCase();
    final techNormalized = techLower.replaceAll(' ', '_').replaceAll('-', '_');
    
    // Try to find reasoning for this tech
    if (reasoning.containsKey(tech)) {
      reasoningText = reasoning[tech] as String?;
    } else if (reasoning.containsKey(techLower)) {
      reasoningText = reasoning[techLower] as String?;
    } else if (reasoning.containsKey(techNormalized)) {
      reasoningText = reasoning[techNormalized] as String?;
    } else {
      // Try partial match
      for (final key in reasoning.keys) {
        if (key.toLowerCase().contains(techLower) || techLower.contains(key.toLowerCase())) {
          reasoningText = reasoning[key] as String?;
          break;
        }
      }
    }
    
    // Default reasoning if not found
    reasoningText ??= 'Selected for optimal performance in this app architecture.';
    
    return GestureDetector(
      onTap: () {
        // Show a dialog with the reasoning for this tech choice
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppColors.cardBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: AppColors.electricCyan.withOpacity(0.3),
                width: 1,
              ),
            ),
            title: Row(
              children: [
                Icon(
                  Iconsax.code,
                  color: AppColors.electricCyan,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  tech,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.electricCyan,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Why this was chosen:',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  reasoningText!,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Got it',
                  style: GoogleFonts.inter(
                    color: AppColors.electricCyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.neonPurple.withOpacity(0.6),
            width: 1,
          ),
        ),
        child: Text(
          tech,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.electricCyan,
          ),
        ),
      ),
    );
  }

  /// Builds a tech stack chip with neon border (legacy, kept for compatibility)
  Widget _buildTechChip(String tech) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.neonPurple.withOpacity(0.6),
          width: 1,
        ),
      ),
      child: Text(
        tech,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.electricCyan,
        ),
      ),
    );
  }

  /// Builds the folder tree with terminal styling and typewriter animation
  Widget _buildFolderTree(String structure) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.codeBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: DefaultTextStyle(
        style: GoogleFonts.jetBrainsMono(
          fontSize: 11,
          color: AppColors.terminalGreen,
          height: 1.5,
        ),
        child: AnimatedTextKit(
          animatedTexts: [
            TypewriterAnimatedText(
              structure,
              speed: const Duration(milliseconds: 20),
            ),
          ],
          totalRepeatCount: 1,
          displayFullTextOnTap: true,
        ),
      ),
    );
  }

  /// Builds the right panel - The Blueprint with tabs
  Widget _buildBlueprintPanel() {
    return GlassContainer(
      padding: const EdgeInsets.all(0),
      child: Column(
        children: [
          // Custom Tab Bar
          _buildCustomTabBar(),
          
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: .cursorrules
                _buildCodeEditor(
                  'cursorrules',
                  _specData['cursorrules'] as String? ?? '',
                  'yaml',
                ),
                
                // Tab 2: architecture.md
                _buildCodeEditor(
                  'architecture',
                  _specData['architecture'] as String? ?? '',
                  'markdown',
                ),
                
                // Tab 3: Master Prompt
                _buildCodeEditor(
                  'master_prompt',
                  _specData['master_prompt'] as String? ?? '',
                  'plaintext',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the custom segmented glass pill tab bar
  Widget _buildCustomTabBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.glassFill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: AppColors.accentGradient,
          borderRadius: BorderRadius.circular(8),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w400,
        ),
        tabs: const [
          Tab(text: 'Rules'),
          Tab(text: 'Architecture'),
          Tab(text: 'Prompt'),
        ],
      ),
    );
  }

  /// Builds the code editor view with syntax highlighting
  /// NOTE: Individual copy buttons removed to reduce confusion
  /// Users should use the main "Copy Master Prompt" button instead
  Widget _buildCodeEditor(String sectionKey, String code, String language) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.editorBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.glassBorder,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: HighlightView(
              code,
              language: language,
              theme: atomOneDarkTheme,
              textStyle: GoogleFonts.jetBrainsMono(
                fontSize: 13,
                height: 1.6,
              ),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ),
    );
  }

  /// Copies content to clipboard with visual feedback
  Future<void> _copyToClipboard(String sectionKey, String content) async {
    // Copy to clipboard
    await Clipboard.setData(ClipboardData(text: content));
    
    // Haptic feedback
    HapticFeedback.mediumImpact();
    
    // Update state to show "Copied!" feedback
    setState(() {
      _copiedSection = sectionKey;
    });
    
    // Show snackbar
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Iconsax.tick_circle, color: Colors.white, size: 18),
              const SizedBox(width: 12),
              Text(
                'Copied to clipboard!',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    
    // Reset the copied state after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copiedSection = null;
        });
      }
    });
  }
}
