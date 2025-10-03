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
    final displayName = (user?.name ?? '').trim().isNotEmpty
        ? (user?.name ?? '').trim()
        : (user?.email ?? 'User').trim();
    final avatarInitial = displayName.isNotEmpty
        ? displayName.characters.first.toUpperCase()
        : 'U';
    final biometricInfo = ref.watch(biometricProvider);

    final goRouter = GoRouter.of(context);
    final canPop = Navigator.of(context).canPop() || goRouter.canPop();

    return Scaffold(
      appBar: AppBar(
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).maybePop();
                  } else if (goRouter.canPop()) {
                    goRouter.pop();
                  }
                },
              )
            : null,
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
                    avatarInitial,
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  displayName,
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
              leading: const Icon(Icons.lock_reset),
              title: const Text('Forgot password'),
              subtitle: const Text('Send reset instructions to your email'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                final email = user?.email.trim();
                final extras = email != null && email.isNotEmpty
                    ? {'prefillEmail': email}
                    : null;
                context.push('/forgot-password', extra: extras);
              },
            ),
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
