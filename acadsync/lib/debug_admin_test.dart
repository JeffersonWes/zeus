import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/admin/presentation/providers/user_management_providers.dart';
import 'features/academic/presentation/providers/academic_providers.dart';

/// Debug screen to test admin functionality
class AdminDebugScreen extends ConsumerStatefulWidget {
  const AdminDebugScreen({super.key});

  @override
  ConsumerState<AdminDebugScreen> createState() => _AdminDebugScreenState();
}

class _AdminDebugScreenState extends ConsumerState<AdminDebugScreen> {
  final _emailController = TextEditingController(text: 'admin@acadsync.com');
  final _passwordController = TextEditingController(text: 'admin123');

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final userStats = ref.watch(userStatsProvider);
    final departments = ref.watch(departmentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Debug Test'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Auth Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Authentication Status',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('Status: ${authState.status}'),
                    Text('User: ${authState.user?.name ?? 'None'}'),
                    Text('Role: ${authState.user?.role ?? 'None'}'),
                    Text('Email: ${authState.user?.email ?? 'None'}'),
                    if (authState.hasError)
                      Text(
                        'Error: ${authState.errorMessage}',
                        style: const TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Login Form
            if (!authState.isAuthenticated) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Admin Login Test',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          border: OutlineInputBorder(),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: authState.isLoading
                            ? null
                            : () {
                                ref.read(authProvider.notifier).login(
                                      email: _emailController.text,
                                      password: _passwordController.text,
                                    );
                              },
                        child: authState.isLoading
                            ? const CircularProgressIndicator()
                            : const Text('Login as Admin'),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            // Admin Data
            if (authState.isAuthenticated) ...[
              // User Stats
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'User Statistics',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      userStats.when(
                        data: (stats) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Users: ${stats['total_users'] ?? 'N/A'}'),
                            Text('Students: ${stats['students'] ?? 'N/A'}'),
                            Text('Teachers: ${stats['teachers'] ?? 'N/A'}'),
                            Text('Admins: ${stats['admins'] ?? 'N/A'}'),
                            Text('Departments: ${stats['departments'] ?? 'N/A'}'),
                          ],
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (error, stack) => Text(
                          'Error: $error',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Departments
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Departments',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      departments.when(
                        data: (depts) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Count: ${depts.length}'),
                            ...depts.take(3).map((dept) => Text('- ${dept.name} (${dept.code})')),
                            if (depts.length > 3) Text('... and ${depts.length - 3} more'),
                          ],
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (error, stack) => Text(
                          'Error: $error',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Actions
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(userStatsProvider);
                      ref.invalidate(departmentsProvider);
                    },
                    child: const Text('Refresh Data'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(authProvider.notifier).logout();
                    },
                    child: const Text('Logout'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
