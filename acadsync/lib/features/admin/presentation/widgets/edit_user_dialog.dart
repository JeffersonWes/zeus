import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/user_model.dart';
import '../../../academic/presentation/providers/academic_provider.dart';
import '../providers/user_management_providers.dart';

class EditUserDialog extends ConsumerStatefulWidget {
  final User user;
  
  const EditUserDialog({super.key, required this.user});

  @override
  ConsumerState<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends ConsumerState<EditUserDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _employeeIdController;
  late final TextEditingController _studentIdController;
  
  late String _selectedRole;
  String? _selectedDepartmentId;
  String? _selectedSectionId;
  int? _selectedYear;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _emailController = TextEditingController(text: widget.user.email);
    _employeeIdController = TextEditingController(text: widget.user.profile?.employeeId);
    _studentIdController = TextEditingController(text: widget.user.profile?.studentId);
    
    _selectedRole = widget.user.role;
    _selectedDepartmentId = widget.user.profile?.departmentId;
    _selectedSectionId = widget.user.profile?.sectionId;
    _selectedYear = widget.user.profile?.year != null ? int.tryParse(widget.user.profile!.year.toString()) : null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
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
                    Icons.edit,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Edit User',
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
                              labelText: 'Department',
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
                            labelText: 'Year',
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
                        ),
                        const SizedBox(height: 16),

                        // Section
                        if (_selectedDepartmentId != null && _selectedYear != null)
                          sectionsAsync?.when(
                            data: (sections) {
                              final filteredSections = sections
                                  .where((s) => s.year == _selectedYear)
                                  .toList();
                              
                              return DropdownButtonFormField<String>(
                                value: _selectedSectionId,
                                decoration: const InputDecoration(
                                  labelText: 'Section',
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
                            labelText: 'Student ID',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge),
                          ),
                        ),
                      ],

                      // Teacher-specific fields
                      if (_selectedRole == AppConstants.roleTeacher) ...[
                        // Employee ID
                        TextFormField(
                          controller: _employeeIdController,
                          decoration: const InputDecoration(
                            labelText: 'Employee ID',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.badge),
                          ),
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
                    onPressed: _updateUser,
                    child: const Text('Update User'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateUser() {
    if (_formKey.currentState!.validate()) {
      ref.read(userManagementNotifierProvider.notifier).updateUser(
            id: widget.user.id,
            name: _nameController.text.trim(),
            email: _emailController.text.trim().toLowerCase(),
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
