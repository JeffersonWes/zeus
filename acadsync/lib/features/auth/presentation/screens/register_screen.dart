import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/auth_models.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/section_model.dart';
import '../providers/auth_provider.dart';
import '../../../academic/presentation/providers/academic_provider.dart';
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
  Department? _selectedDepartment;
  Section? _selectedSection;
  int _selectedYear = 2;
  bool _hasNavigated = false;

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
        departmentId: _selectedDepartment?.id,
        sectionId: _selectedSection?.id,
        year: _selectedYear,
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

                // Year Selection (for students)
                if (_selectedRole == AppConstants.roleStudent)
                  _buildYearDropdown(),

                const SizedBox(height: 16),

                // Department Selection
                _buildDepartmentDropdown(),

                const SizedBox(height: 16),

                // Section Selection
                _buildSectionDropdown(),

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

  Widget _buildYearDropdown() {
    final theme = Theme.of(context);
    final years = [1, 2, 3, 4];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Year',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: _selectedYear,
          items: years.map((year) {
            return DropdownMenuItem(
              value: year,
              child: Text('Year $year'),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedYear = value!;
              _selectedSection = null; // Reset section when year changes
            });
          },
          validator: (value) {
            if (value == null) {
              return 'Please select your year';
            }
            return null;
          },
          decoration: const InputDecoration(
            hintText: 'Select Year',
            prefixIcon: Icon(Icons.school_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildDepartmentDropdown() {
    final theme = Theme.of(context);
    final departmentsAsync = ref.watch(departmentsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _selectedRole == AppConstants.roleAdmin ? 'Department (Optional)' : 'Department',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        departmentsAsync.when(
          data: (departments) {
            return DropdownButtonFormField<Department>(
              value: _selectedDepartment,
              items: departments.map((department) {
                return DropdownMenuItem(
                  value: department,
                  child: Text(department.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedDepartment = value;
                  _selectedSection = null; // Reset section when department changes
                });
              },
              validator: (value) {
                // Department is optional for admin users
                if (value == null && _selectedRole != AppConstants.roleAdmin) {
                  return 'Please select your department';
                }
                return null;
              },
              decoration: InputDecoration(
                hintText: _selectedRole == AppConstants.roleAdmin 
                    ? 'Select Department (Optional)' 
                    : 'Select Department',
                prefixIcon: const Icon(Icons.business_outlined),
              ),
            );
          },
          loading: () => const CircularProgressIndicator(),
          error: (error, stack) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Failed to load departments: ${error.toString()}',
                        style: TextStyle(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.refresh(departmentsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionDropdown() {
    final theme = Theme.of(context);
    final sectionsAsync = ref.watch(sectionsByDepartmentAndYearProvider((
      departmentId: _selectedDepartment?.id,
      year: _selectedRole == AppConstants.roleStudent ? _selectedYear : null,
    )));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _selectedRole == AppConstants.roleAdmin ? 'Section (Optional)' : 'Section',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        if (_selectedDepartment == null)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Text(
                  'Please select a department first',
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          )
        else
          sectionsAsync.when(
            data: (sections) {
              if (sections.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'No sections available for the selected criteria',
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return DropdownButtonFormField<Section>(
                value: _selectedSection,
                items: sections.map((section) {
                  return DropdownMenuItem(
                    value: section,
                    child: Text('${section.name} (Year ${section.year})'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedSection = value;
                  });
                },
                validator: (value) {
                  // Section is optional for admin users
                  if (value == null && _selectedRole != AppConstants.roleAdmin) {
                    return 'Please select your section';
                  }
                  return null;
                },
                decoration: InputDecoration(
                  hintText: _selectedRole == AppConstants.roleAdmin 
                      ? 'Select Section (Optional)' 
                      : 'Select Section',
                  prefixIcon: const Icon(Icons.class_outlined),
                ),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error: (error, stack) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Failed to load sections: ${error.toString()}',
                          style: TextStyle(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => ref.refresh(sectionsByDepartmentAndYearProvider((
                    departmentId: _selectedDepartment?.id,
                    year: _selectedRole == AppConstants.roleStudent ? _selectedYear : null,
                  ))),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
