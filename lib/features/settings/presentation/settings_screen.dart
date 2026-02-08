import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:iconsax/iconsax.dart';
import 'package:spec_architect/core/constants/app_constants.dart';
import 'package:spec_architect/core/theme/app_colors.dart';
import 'package:spec_architect/features/home/presentation/widgets/glass_container.dart';
import 'package:spec_architect/services/auth_service.dart';

/// Settings screen for the application
/// This is where users can view app information
class SettingsScreen extends ConsumerStatefulWidget {
  /// Creates a new [SettingsScreen] instance
  const SettingsScreen({
    super.key,
    this.showBackButton = true,
    this.forceAuth = false,
  });

  /// Whether to show the back button in the app bar
  final bool showBackButton;

  /// Whether this screen is shown as a required auth gate
  final bool forceAuth;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isAuthLoading = false;
  String? _authError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    // Get the theme
    final theme = Theme.of(context);
    
    // Build the screen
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
              // App bar with back button
              _buildAppBar(theme),
              
              // Main content
              Expanded(
                child: _buildContent(theme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuthRequiredCallout(ThemeData theme) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Iconsax.lock_1,
            color: AppColors.electricCyan,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sign in required',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Create an account or sign in to track purchases and credits across devices.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  /// Builds the app bar with back button
  Widget _buildAppBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          if (widget.showBackButton)
            IconButton(
              onPressed: () => context.go('/'),
              icon: const Icon(
                Iconsax.arrow_left,
                color: AppColors.textPrimary,
              ),
            )
          else
            const SizedBox(width: 48),
          
          Text(
            widget.forceAuth ? 'Sign in required' : 'Settings',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
  
  /// Builds the main content of the screen
  Widget _buildContent(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.forceAuth) ...[
            _buildAuthRequiredCallout(theme),
            const SizedBox(height: 24),
          ],

          // About section
          Text(
            'About',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.electricCyan,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // About content
          GlassContainer(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App name
                Text(
                  'Planar AI',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Description
                Text(
                  'Planar AI is a consultative AI architect that helps you design and plan your applications. Simply describe your app idea and Planar AI will generate a complete architecture specification.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Version
                Text(
                  'Version 1.0.0',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          // How to use section
          Text(
            'How to Use',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.electricCyan,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // How to use content
          GlassContainer(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Steps
                Text(
                  '1. Describe your app idea in the text field or use voice input\n'
                  '2. Answer any clarifying questions from Planar AI\n'
                  '3. Review and copy the generated architecture specification\n'
                  '4. Paste the specification into Cursor or Windsurf to build your app',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Account section
          Text(
            'Account',
            style: theme.textTheme.titleLarge?.copyWith(
              color: AppColors.electricCyan,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          GlassContainer(
            padding: const EdgeInsets.all(24),
            child: _buildAccountSection(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSection(ThemeData theme) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        final user = snapshot.data;

        if (user != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Signed in',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                user.email ?? user.displayName ?? user.uid,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              _buildAuthButton(
                label: 'Sign out',
                isPrimary: false,
                onPressed: _isAuthLoading ? null : _handleSignOut,
              ),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You are not signed in.',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We\'ll prompt you to sign in when you start creating architectures.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            _buildAuthButton(
              label: 'Back to Architect',
              isPrimary: true,
              onPressed: () => context.go(AppConstants.homeRoute),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAuthField({
    required TextEditingController controller,
    required String hintText,
    required bool isPassword,
    required ThemeData theme,
  }) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: isPassword ? TextInputType.visiblePassword : TextInputType.emailAddress,
        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hintText,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary.withOpacity(0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthButton({
    required String label,
    required bool isPrimary,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? AppColors.electricCyan : AppColors.glassFill,
          foregroundColor: isPrimary ? Colors.black : AppColors.textPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: AppColors.glassBorder,
            ),
          ),
        ),
        child: _isAuthLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  Future<void> _handleEmailSignIn() async {
    await _handleEmailAuth(isSignUp: false);
  }

  Future<void> _handleEmailSignUp() async {
    await _handleEmailAuth(isSignUp: true);
  }

  Future<void> _handleEmailAuth({required bool isSignUp}) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!email.contains('@') || password.length < 6) {
      setState(() => _authError = 'Enter a valid email and password.');
      return;
    }

    setState(() {
      _isAuthLoading = true;
      _authError = null;
    });

    try {
      if (isSignUp) {
        await _authService.signUpWithEmail(email, password);
      } else {
        await _authService.signInWithEmail(email, password);
      }
    } catch (e) {
      _authError = _formatAuthError(e);
    } finally {
      if (mounted) {
        setState(() => _isAuthLoading = false);
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isAuthLoading = true;
      _authError = null;
    });

    try {
      await _authService.signInWithGoogle();
    } catch (e) {
      _authError = _formatAuthError(e);
    } finally {
      if (mounted) {
        setState(() => _isAuthLoading = false);
      }
    }
  }

  Future<void> _handlePasswordReset() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      setState(() => _authError = 'Enter your email to reset password.');
      return;
    }

    setState(() {
      _isAuthLoading = true;
      _authError = null;
    });

    try {
      await _authService.sendPasswordResetEmail(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Password reset email sent to $email'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      _authError = _formatAuthError(e);
    } finally {
      if (mounted) {
        setState(() => _isAuthLoading = false);
      }
    }
  }

  Future<void> _handleSignOut() async {
    setState(() {
      _isAuthLoading = true;
      _authError = null;
    });

    try {
      await _authService.signOut();
    } catch (e) {
      _authError = _formatAuthError(e);
    } finally {
      if (mounted) {
        setState(() => _isAuthLoading = false);
      }
    }
  }

  String _formatAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'configuration-not-found':
          return 'Authentication is not enabled for this Firebase project. Enable Email/Password or Google sign-in in Firebase Console → Authentication.';
        case 'operation-not-allowed':
          return 'This sign-in method is disabled. Enable it in Firebase Console → Authentication.';
        case 'email-already-in-use':
          return 'That email is already in use. Try signing in instead.';
        case 'invalid-email':
          return 'Enter a valid email address.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'user-not-found':
          return 'No account found for this email.';
        case 'wrong-password':
          return 'Incorrect password. Try again.';
        case 'network-request-failed':
          return 'Network error. Check your connection and try again.';
        default:
          return error.message ?? error.code;
      }
    }

    return error.toString();
  }
}
