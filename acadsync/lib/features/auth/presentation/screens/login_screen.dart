import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/auth_models.dart';
import '../../../../core/services/storage_service.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/password_field.dart';
import '../widgets/loading_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _rememberMe = false;
  bool _hasNavigated = false;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _prefillRememberedEmail();
    _checkBiometricAuth();
    _loadBiometricPreference();
  }

  void _prefillRememberedEmail() {
    final rememberedEmail = StorageService.getRememberedEmail();
    if (rememberedEmail != null) {
      _emailController.text = rememberedEmail;
      _rememberMe = true;
    }
  }

  void _checkBiometricAuth() async {
    final authNotifier = ref.read(authProvider.notifier);
    final biometricAvailable = await authNotifier.isBiometricAvailable();
    
    if (mounted) {
      setState(() {
        _biometricAvailable = biometricAvailable;
      });
    }
  }

  void _loadBiometricPreference() {
    setState(() {
      _biometricEnabled = StorageService.getBiometricEnabled();
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authNotifier = ref.read(authProvider.notifier);
    
    try {
      await authNotifier.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
    } catch (e) {
      // Error handling is done in the provider
      // UI will react to state changes
    }
  }

  void _handleBiometricLogin() async {
    final authNotifier = ref.read(authProvider.notifier);
    
    try {
      final success = await authNotifier.authenticateWithBiometrics();
      if (!success && mounted) {
        _showSnackBar('Biometric authentication failed or cancelled');
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Biometric authentication error: ${e.toString()}');
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final biometricInfo = ref.watch(biometricProvider);

    // Listen to auth state changes
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.hasError) {
        _showSnackBar(next.errorMessage!);
      }

      if (next.status == AuthStatus.unauthenticated || next.status == AuthStatus.error) {
        _hasNavigated = false;
      }

      if (next.isAuthenticated && !_hasNavigated) {
        _hasNavigated = true;
        _navigateToDashboard(next.user?.role);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                // Logo and Title
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.school,
                          size: 40,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Welcome Back',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sign in to your AcadSync account',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 48),

                // Email Field
                CustomTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'Enter your email address',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!ref.read(authProvider.notifier).isValidEmail(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Password Field
                PasswordField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Remember Me and Forgot Password
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                    ),
                    const Text('Remember me'),
                    const Spacer(),
                    TextButton(
                      onPressed: () => context.go('/forgot-password'),
                      child: const Text('Forgot Password?'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Login Button
                LoadingButton(
                  onPressed: _handleLogin,
                  isLoading: authState.isLoading,
                  child: const Text('Sign In'),
                ),

                const SizedBox(height: 16),

                // Biometric Login Button
                biometricInfo.when(
                  data: (info) {
                    if (info.isAvailable && _biometricEnabled) {
                      return OutlinedButton.icon(
                        onPressed: authState.isLoading ? null : _handleBiometricLogin,
                        icon: Icon(_getBiometricIcon(info.availableTypes)),
                        label: Text(_getBiometricLabel(info.availableTypes)),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                ),

                if (_biometricAvailable) ...[
                  const SizedBox(height: 16),
                  SwitchListTile.adaptive(
                    value: _biometricEnabled,
                    title: const Text('Enable biometric sign-in'),
                    onChanged: (value) async {
                      setState(() {
                        _biometricEnabled = value;
                      });
                      await ref.read(authProvider.notifier).enableBiometric(value);
                    },
                  ),
                ],

                const SizedBox(height: 32),

                // Divider
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 32),

                // Register Button
                OutlinedButton(
                  onPressed: authState.isLoading 
                      ? null 
                      : () => context.go('/register'),
                  child: const Text('Create New Account'),
                ),

                const SizedBox(height: 24),

                // Terms and Privacy
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      Text(
                        'By continuing, you agree to our ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          // TODO: Show terms
                        },
                        child: Text(
                          'Terms of Service',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Text(
                        ' and ',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          // TODO: Show privacy policy
                        },
                        child: Text(
                          'Privacy Policy',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToDashboard(String? role) {
    if (!mounted) return;

    switch (role) {
      case AppConstants.roleStudent:
        context.go('/student-dashboard');
        break;
      case AppConstants.roleTeacher:
        context.go('/teacher-dashboard');
        break;
      case AppConstants.roleAdmin:
        context.go('/admin-dashboard');
        break;
      default:
        context.go('/login');
    }
  }

  IconData _getBiometricIcon(List availableTypes) {
    if (availableTypes.contains('face')) {
      return Icons.face;
    } else if (availableTypes.contains('fingerprint')) {
      return Icons.fingerprint;
    }
    return Icons.security;
  }

  String _getBiometricLabel(List availableTypes) {
    if (availableTypes.contains('face')) {
      return 'Sign in with Face ID';
    } else if (availableTypes.contains('fingerprint')) {
      return 'Sign in with Fingerprint';
    }
    return 'Sign in with Biometrics';
  }
}
