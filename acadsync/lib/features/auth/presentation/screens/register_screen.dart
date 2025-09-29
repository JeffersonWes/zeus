import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/auth_models.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/password_field.dart';
import '../widgets/loading_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _studentIdController = TextEditingController();

  String _selectedRole = AppConstants.roleStudent;
  String? _selectedDepartment;
  String? _selectedSection;
  bool _hasNavigated = false;

  // Mock data - in real app, this would come from API
  final List<String> _departments = [
    'Computer Science',
    'Information Technology',
    'Electronics',
    'Mechanical',
    'Civil',
    'Electrical',
  ];

  final Map<String, List<String>> _sections = {
    'Computer Science': ['CSE-A', 'CSE-B', 'CSE-C'],
    'Information Technology': ['IT-A', 'IT-B'],
    'Electronics': ['ECE-A', 'ECE-B'],
    'Mechanical': ['MECH-A', 'MECH-B'],
    'Civil': ['CIVIL-A'],
    'Electrical': ['EEE-A', 'EEE-B'],
  };

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _employeeIdController.dispose();
    _studentIdController.dispose();
    super.dispose();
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

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final authNotifier = ref.read(authProvider.notifier);

    try {
      await authNotifier.register(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        name: _nameController.text.trim(),
        role: _selectedRole,
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        departmentId: _selectedDepartment,
        sectionId: _selectedSection,
        employeeId: _selectedRole == AppConstants.roleTeacher || _selectedRole == AppConstants.roleAdmin
            ? _employeeIdController.text.trim()
            : null,
        studentId: _selectedRole == AppConstants.roleStudent
            ? _studentIdController.text.trim()
            : null,
      );
    } catch (e) {
      // Error handling is done in the provider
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
      appBar: AppBar(
        title: const Text('Create Account'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person_add,
                          size: 30,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Join AcadSync',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create your account to get started',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Role Selection
                Text(
                  'Select Your Role',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildRoleChip(AppConstants.roleStudent, 'Student', Icons.school),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildRoleChip(AppConstants.roleTeacher, 'Teacher', Icons.person),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildRoleChip(AppConstants.roleAdmin, 'Admin', Icons.admin_panel_settings),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Name Field
                CustomTextField(
                  controller: _nameController,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  prefixIcon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your full name';
                    }
                    if (value.trim().length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Email Field
                CustomTextField(
                  controller: _emailController,
                  label: 'Email Address',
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

                // Phone Field
                CustomTextField(
                  controller: _phoneController,
                  label: 'Phone Number (Optional)',
                  hint: 'Enter your phone number',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_outlined,
                  validator: (value) {
                    if (value != null && value.isNotEmpty && value.length < 10) {
                      return 'Please enter a valid phone number';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Department Selection
                _buildDropdownField(
                  label: 'Department',
                  value: _selectedDepartment,
                  items: _departments,
                  onChanged: (value) {
                    setState(() {
                      _selectedDepartment = value;
                      _selectedSection = null; // Reset section when department changes
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select your department';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Section Selection
                _buildDropdownField(
                  label: 'Section',
                  value: _selectedSection,
                  items: _selectedDepartment != null ? _sections[_selectedDepartment!] ?? [] : [],
                  onChanged: (value) {
                    setState(() {
                      _selectedSection = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select your section';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Role-specific ID fields
                if (_selectedRole == AppConstants.roleStudent)
                  CustomTextField(
                    controller: _studentIdController,
                    label: 'Student ID',
                    hint: 'Enter your student ID',
                    prefixIcon: Icons.badge_outlined,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your student ID';
                      }
                      return null;
                    },
                  ),

                if (_selectedRole == AppConstants.roleTeacher || _selectedRole == AppConstants.roleAdmin)
                  CustomTextField(
                    controller: _employeeIdController,
                    label: 'Employee ID',
                    hint: 'Enter your employee ID',
                    prefixIcon: Icons.badge_outlined,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your employee ID';
                      }
                      return null;
                    },
                  ),

                const SizedBox(height: 16),

                // Password Field
                PasswordField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Create a strong password',
                  showStrengthIndicator: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (!ref.read(authProvider.notifier).validatePassword(value).values.every((v) => v)) {
                      return 'Password does not meet requirements';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Confirm Password Field
                PasswordField(
                  controller: _confirmPasswordController,
                  label: 'Confirm Password',
                  hint: 'Re-enter your password',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 32),

                // Register Button
                LoadingButton(
                  onPressed: _handleRegister,
                  isLoading: authState.isLoading,
                  child: const Text('Create Account'),
                ),

                const SizedBox(height: 16),

                // Login Link
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: theme.textTheme.bodyMedium,
                      ),
                      GestureDetector(
                        onTap: authState.isLoading ? null : () => context.go('/login'),
                        child: Text(
                          'Sign In',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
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

  Widget _buildRoleChip(String role, String label, IconData icon) {
    final theme = Theme.of(context);
    final isSelected = _selectedRole == role;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surface,
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          validator: validator,
          decoration: InputDecoration(
            hintText: 'Select $label',
            prefixIcon: const Icon(Icons.business_outlined),
          ),
        ),
      ],
    );
  }
}
