import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../academic/presentation/providers/academic_provider.dart';
import '../providers/user_management_providers.dart';

class CreateUserDialog extends ConsumerStatefulWidget {
  const CreateUserDialog({super.key});

  @override
  ConsumerState<CreateUserDialog> createState() => _CreateUserDialogState();
}

class _CreateUserDialogState extends ConsumerState<CreateUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _studentIdController = TextEditingController();
  
  String _selectedRole = AppConstants.roleStudent;
  String? _selectedDepartmentId;
  String? _selectedSectionId;
  int? _selectedYear;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _employeeIdController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final departmentsAsync = ref.watch(departmentsProvider);
    final sectionsAsync = _selectedDepartmentId != null
        ? ref.watch(sectionsProvider(_selectedDepartmentId))
        : null;

    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.person_add,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Create New User',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Email
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter email';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Password
                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Password *',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                        obscureText: _obscurePassword,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Role
                      DropdownButtonFormField<String>(
                        value: _selectedRole,
                        decoration: const InputDecoration(
                          labelText: 'Role *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.badge),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: AppConstants.roleStudent,
                            child: Text('Student'),
                          ),
                          DropdownMenuItem(
                            value: AppConstants.roleTeacher,
                            child: Text('Teacher'),
                          ),
                          DropdownMenuItem(
                            value: AppConstants.roleAdmin,
                            child: Text('Admin'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedRole = value!;
                            _selectedDepartmentId = null;
                            _selectedSectionId = null;
                            _selectedYear = null;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Department
                      departmentsAsync.when(
                        data: (departments) {
                          return DropdownButtonFormField<String>(
                            value: _selectedDepartmentId,
                            decoration: const InputDecoration(
                              labelText: 'Department *',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.business),
                            ),
                            items: departments.map((dept) {
                              return DropdownMenuItem(
                                value: dept.id,
                                child: Text(dept.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedDepartmentId = value;
                                _selectedSectionId = null;
                              });
                            },
                            validator: (value) {
                              if (_selectedRole != AppConstants.roleAdmin && value == null) {
                                return 'Please select department';
                              }
                              return null;
                            },
                          );
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (_, __) => const Text('Error loading departments'),
                      ),
                      const SizedBox(height: 16),

                      // Student-specific fields
                      if (_selectedRole == AppConstants.roleStudent) ...[
                        // Year
                        DropdownButtonFormField<int>(
                          value: _selectedYear,
                          decoration: const InputDecoration(
                            labelText: 'Year *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          items: List.generate(4, (index) {
                            final year = index + 1;
                            return DropdownMenuItem(
                              value: year,
                              child: Text('Year $year'),
                            );
                          }),
                          onChanged: (value) {
                            setState(() {
                              _selectedYear = value;
                              _selectedSectionId = null;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select year';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Section (filtered by year)
                        if (_selectedDepartmentId != null && _selectedYear != null)
                          sectionsAsync?.when(
                            data: (sections) {
                              final filteredSections = sections
                                  .where((s) => s.year == _selectedYear)
                                  .toList();
                              
                              return DropdownButtonFormField<String>(
                                value: _selectedSectionId,
                                decoration: const InputDecoration(
                                  labelText: 'Section *',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.class_),
                                ),
                                items: filteredSections.map((section) {
                                  return DropdownMenuItem(
                                    value: section.id,
                                    child: Text(section.name),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedSectionId = value;
                                  });
                                },
                                validator: (value) {
                                  if (value == null) {
                                    return 'Please select section';
                                  }
                                  return null;
                                },
                              );
                            },
                            loading: () => const LinearProgressIndicator(),
                            error: (_, __) => const Text('Error loading sections'),
                          ) ?? const SizedBox.shrink(),
                        const SizedBox(height: 16),

                        // Student ID
                        TextFormField(
                          controller: _studentIdController,
                          decoration: const InputDecoration(
                            labelText: 'Student ID *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter student ID';
                            }
                            return null;
                          },
                        ),
                      ],

                      // Teacher-specific fields
                      if (_selectedRole == AppConstants.roleTeacher) ...[
                        // Employee ID
                        TextFormField(
                          controller: _employeeIdController,
                          decoration: const InputDecoration(
                            labelText: 'Employee ID *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter employee ID';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _createUser,
                    child: const Text('Create User'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _createUser() {
    if (_formKey.currentState!.validate()) {
      ref.read(userManagementNotifierProvider.notifier).createUser(
            name: _nameController.text.trim(),
            email: _emailController.text.trim().toLowerCase(),
            password: _passwordController.text,
            role: _selectedRole,
            departmentId: _selectedDepartmentId,
            sectionId: _selectedSectionId,
            employeeId: _selectedRole == AppConstants.roleTeacher
                ? _employeeIdController.text.trim()
                : null,
            studentId: _selectedRole == AppConstants.roleStudent
                ? _studentIdController.text.trim()
                : null,
            year: _selectedYear,
          );
      Navigator.pop(context);
    }
  }
}
