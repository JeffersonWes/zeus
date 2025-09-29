import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/storage_service.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late bool _biometricEnabled;

  @override
  void initState() {
    super.initState();
    _biometricEnabled = StorageService.getBiometricEnabled();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final biometricInfo = ref.watch(biometricProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    user?.name.substring(0, 1).toUpperCase() ?? 'U',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user?.name ?? 'User',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'user@example.com',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Role'),
                  subtitle: Text(user?.role ?? 'N/A'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.location_city_outlined),
                  title: const Text('Department'),
                  subtitle: Text(user?.profile?.departmentName ?? 'N/A'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.group_outlined),
                  title: const Text('Section'),
                  subtitle: Text(user?.profile?.sectionName ?? 'N/A'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          biometricInfo.when(
            data: (info) {
              if (!info.isAvailable) {
                return const SizedBox.shrink();
              }

              return Card(
                child: SwitchListTile.adaptive(
                  value: _biometricEnabled,
                  secondary: const Icon(Icons.fingerprint),
                  title: const Text('Enable biometric sign-in'),
                  subtitle: Text(
                    info.availableTypes.isNotEmpty
                        ? 'Allows quick access using biometrics'
                        : 'Biometric type unavailable on this device',
                  ),
                  onChanged: (value) async {
                    setState(() {
                      _biometricEnabled = value;
                    });
                    await ref.read(authProvider.notifier).enableBiometric(value);
                  },
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (!mounted) return;
                context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}
