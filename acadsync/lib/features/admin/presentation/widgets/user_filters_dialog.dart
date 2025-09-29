import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';

class UserFiltersDialog extends StatefulWidget {
  final String? currentRole;
  final Function(String?) onApply;

  const UserFiltersDialog({
    super.key,
    this.currentRole,
    required this.onApply,
  });

  @override
  State<UserFiltersDialog> createState() => _UserFiltersDialogState();
}

class _UserFiltersDialogState extends State<UserFiltersDialog> {
  String? _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.currentRole;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Filter Users'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Role',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _selectedRole == null,
                onSelected: (selected) {
                  setState(() {
                    _selectedRole = null;
                  });
                },
              ),
              FilterChip(
                label: const Text('Students'),
                selected: _selectedRole == AppConstants.roleStudent,
                onSelected: (selected) {
                  setState(() {
                    _selectedRole = selected ? AppConstants.roleStudent : null;
                  });
                },
              ),
              FilterChip(
                label: const Text('Teachers'),
                selected: _selectedRole == AppConstants.roleTeacher,
                onSelected: (selected) {
                  setState(() {
                    _selectedRole = selected ? AppConstants.roleTeacher : null;
                  });
                },
              ),
              FilterChip(
                label: const Text('Admins'),
                selected: _selectedRole == AppConstants.roleAdmin,
                onSelected: (selected) {
                  setState(() {
                    _selectedRole = selected ? AppConstants.roleAdmin : null;
                  });
                },
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            setState(() {
              _selectedRole = null;
            });
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onApply(_selectedRole);
            Navigator.pop(context);
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
