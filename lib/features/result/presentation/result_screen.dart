import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:animate_do/animate_do.dart';
import 'package:go_router/go_router.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/core/theme/app_typography.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';
import 'package:spec_architect/features/result/presentation/widgets/copy_button.dart';
import 'package:spec_architect/features/result/presentation/widgets/tech_stack_chip.dart';
import 'package:url_launcher/url_launcher.dart';

/// The result screen of the application
/// This is where users see the generated specification
class ResultScreen extends StatelessWidget {
  /// The generated specification markdown
  final String specification;

  /// Creates a new [ResultScreen] instance
  const ResultScreen({
    super.key,
    required this.specification,
  });

  @override
  Widget build(BuildContext context) {
    // Get the screen size
    final size = MediaQuery.of(context).size;
    
    // Get the theme
    final theme = Theme.of(context);
    
    // Check if we're on a desktop-sized screen
    final isDesktop = size.width > 900;
    
    // Extract the title from the markdown
    final title = _extractTitle(specification);
    
    // Extract the tech stack from the markdown
    final techStack = _extractTechStack(specification);
    
    // Build the screen based on the screen size
    return Scaffold(
      // Use a gradient background
      body: Container(
        // Apply the gradient background
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        // Add the content
        child: SafeArea(
          child: Column(
            children: [
              // App bar with back button and actions
              _buildAppBar(context, theme),
              
              // Main content area
              Expanded(
                child: isDesktop
                    ? _buildDesktopLayout(context, theme, title, techStack)
                    : _buildMobileLayout(context, theme, title, techStack),
              ),
            ],
          ),
        ),
      ),
      // Floating action button to copy the specification
      floatingActionButton: FadeInUp(
        duration: AppConstants.mediumAnimationDuration,
        child: CopyButton(
          text: specification,
        ),
      ),
    );
  }
  
  /// Builds the app bar with back button and actions
  Widget _buildAppBar(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () => context.go(AppConstants.homeRoute),
            icon: const Icon(
              Iconsax.arrow_left,
              color: AppColors.textPrimary,
            ),
          ),
          
          // Title
          Text(
            'Generated Specification',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const Spacer(),
          
          // New button
          TextButton.icon(
            onPressed: () => context.go(AppConstants.homeRoute),
            icon: const Icon(Iconsax.add),
            label: const Text('New'),
          ),
        ],
      ),
    );
  }
  
  /// Builds the desktop layout with split view
  Widget _buildDesktopLayout(
    BuildContext context,
    ThemeData theme,
    String title,
    List<String> techStack,
  ) {
    return Row(
      children: [
        // Left panel (Summary)
        SizedBox(
          width: 300,
          child: _buildSummaryPanel(context, theme, title, techStack),
        ),
        
        // Right panel (The Code)
        Expanded(
          child: _buildCodePanel(context, theme),
        ),
      ],
    );
  }
  
  /// Builds the mobile layout with stacked view
  Widget _buildMobileLayout(
    BuildContext context,
    ThemeData theme,
    String title,
    List<String> techStack,
  ) {
    return Column(
      children: [
        // Summary panel
        SizedBox(
          height: 200,
          child: _buildSummaryPanel(context, theme, title, techStack),
        ),
        
        // Code panel
        Expanded(
          child: _buildCodePanel(context, theme),
        ),
      ],
    );
  }
  
  /// Builds the summary panel
  Widget _buildSummaryPanel(
    BuildContext context,
    ThemeData theme,
    String title,
    List<String> techStack,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GlassContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            FadeInLeft(
              duration: AppConstants.mediumAnimationDuration,
              child: Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: AppColors.electricCyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Tech stack label
            FadeInLeft(
              delay: const Duration(milliseconds: 100),
              duration: AppConstants.mediumAnimationDuration,
              child: Text(
                'Suggested Tech Stack',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Tech stack chips
            Expanded(
              child: FadeInLeft(
                delay: const Duration(milliseconds: 200),
                duration: AppConstants.mediumAnimationDuration,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: techStack.map((tech) {
                    return TechStackChip(
                      label: tech,
                      icon: _getTechIcon(tech),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Builds the code panel
  Widget _buildCodePanel(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GlassContainer(
        child: _buildMarkdownContent(context, theme),
      ),
    );
  }
  
  /// Builds the markdown content area
  Widget _buildMarkdownContent(BuildContext context, ThemeData theme) {
    // Try to parse the specification as JSON
    try {
      final jsonData = jsonDecode(specification);
      return Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Project name
                Text(
                  'Project: ${jsonData['project_name']}',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: AppColors.electricCyan,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Tech stack
                Text(
                  'Tech Stack:',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.neonPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: (jsonData['tech_stack'] as List<dynamic>)
                      .map<Widget>((tech) => TechStackChip(label: tech.toString()))
                      .toList(),
                ),
                const SizedBox(height: 24),
                
                // Folder structure
                Text(
                  'Folder Structure:',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.neonPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.codeBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    jsonData['folder_structure_tree'].toString(),
                    style: GoogleFonts.jetBrainsMono(
                      color: AppColors.electricCyan,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Files section 1
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cursor Rules (.cursorrules)',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.neonPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.codeBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        jsonData['file_1_cursorrules'].toString(),
                        style: GoogleFonts.jetBrainsMono(
                          color: AppColors.electricCyan,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Files section 2
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Architecture Blueprint (architecture.md)',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.neonPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.codeBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        jsonData['file_2_architecture_md'].toString(),
                        style: GoogleFonts.jetBrainsMono(
                          color: AppColors.electricCyan,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Files section 3
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Master Prompt',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.neonPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.codeBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SelectableText(
                        jsonData['file_3_master_prompt'].toString(),
                        style: GoogleFonts.jetBrainsMono(
                          color: AppColors.electricCyan,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      );
    } catch (e) {
      // If not valid JSON, display as regular markdown
      return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          child: MarkdownBody(
            data: specification,
            styleSheet: MarkdownStyleSheet(
              h1: theme.textTheme.headlineMedium?.copyWith(
                color: AppColors.electricCyan,
                fontWeight: FontWeight.bold,
              ),
              h2: theme.textTheme.titleLarge?.copyWith(
                color: AppColors.neonPurple,
                fontWeight: FontWeight.bold,
              ),
              h3: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
              p: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textPrimary,
              ),
              code: GoogleFonts.jetBrainsMono(
                backgroundColor: AppColors.codeBackground,
                color: AppColors.electricCyan,
                fontSize: 14,
              ),
              codeblockDecoration: BoxDecoration(
                color: AppColors.codeBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              tableHead: theme.textTheme.labelLarge?.copyWith(
                color: AppColors.electricCyan,
                fontWeight: FontWeight.bold,
              ),
              tableBody: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
              tableBorder: TableBorder.all(
                color: AppColors.surfaceLight,
                width: 1,
              ),
              tableColumnWidth: const FixedColumnWidth(150),
              tableCellsPadding: const EdgeInsets.all(8),
              listBullet: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.electricCyan,
              ),
            ),
            onTapLink: (text, href, title) {
              if (href != null) {
                launchUrl(Uri.parse(href));
              }
            },
          ),
      );
    }
  }
  
  /// Extracts the title from the markdown
  String _extractTitle(String markdown) {
    // Look for the first h1 heading
    final match = RegExp(r'^# (.+)$', multiLine: true).firstMatch(markdown);
    
    // Return the title or a default title
    return match?.group(1) ?? 'Technical Specification';
  }
  
  /// Extracts the tech stack from the markdown
  List<String> _extractTechStack(String markdown) {
    // Define common tech keywords to look for
    final techKeywords = [
      'Flutter', 'React', 'Angular', 'Vue', 'Svelte',
      'Node.js', 'Express', 'Django', 'Laravel', 'Rails',
      'PostgreSQL', 'MySQL', 'MongoDB', 'Firebase',
      'AWS', 'Azure', 'Google Cloud',
      'Docker', 'Kubernetes',
      'GraphQL', 'REST',
      'TypeScript', 'JavaScript', 'Python', 'Ruby', 'PHP', 'Go', 'Rust',
    ];
    
    // Find all occurrences of tech keywords in the markdown
    final techStack = <String>{};
    for (final tech in techKeywords) {
      if (markdown.contains(tech)) {
        techStack.add(tech);
      }
    }
    
    // Return the tech stack or a default list
    return techStack.isEmpty
        ? ['Flutter', 'Firebase', 'Node.js']
        : techStack.toList();
  }
  
  /// Gets the icon for a tech
  IconData? _getTechIcon(String tech) {
    // Map tech to icons
    switch (tech.toLowerCase()) {
      case 'flutter':
        return Iconsax.code;
      case 'react':
        return Iconsax.code_1;
      case 'angular':
        return Iconsax.code_circle;
      case 'vue':
        return Iconsax.code;
      case 'node.js':
        return Iconsax.code;
      case 'express':
        return Iconsax.code;
      case 'django':
        return Iconsax.code;
      case 'laravel':
        return Iconsax.code;
      case 'rails':
        return Iconsax.code;
      case 'postgresql':
        return Iconsax.data;
      case 'mysql':
        return Iconsax.data;
      case 'mongodb':
        return Iconsax.data;
      case 'firebase':
        return Iconsax.cloud;
      case 'aws':
        return Iconsax.cloud;
      case 'azure':
        return Iconsax.cloud;
      case 'google cloud':
        return Iconsax.cloud;
      case 'docker':
        return Iconsax.box;
      case 'kubernetes':
        return Iconsax.box_1;
      case 'graphql':
        return Iconsax.data;
      case 'rest':
        return Iconsax.data;
      default:
        return Iconsax.code;
    }
  }
}
