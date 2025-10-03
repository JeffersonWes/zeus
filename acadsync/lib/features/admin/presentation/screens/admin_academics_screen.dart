import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/department_model.dart';
import '../../../../core/models/section_model.dart';
import '../../../../core/models/subject_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../academic/presentation/providers/academic_providers.dart';
import '../../../schedule/presentation/providers/schedule_providers.dart';

class AdminAcademicsScreen extends ConsumerStatefulWidget {
  const AdminAcademicsScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<AdminAcademicsScreen> createState() => _AdminAcademicsScreenState();
}

class _AdminAcademicsScreenState extends ConsumerState<AdminAcademicsScreen>
    with SingleTickerProviderStateMixin {
  static const _tabs = [
    _AcademicsTabConfig(title: 'Departments', icon: Icons.business),
    _AcademicsTabConfig(title: 'Sections', icon: Icons.class_),
    _AcademicsTabConfig(title: 'Subjects', icon: Icons.menu_book_outlined),
    _AcademicsTabConfig(title: 'Periods', icon: Icons.access_time),
  ];

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    final index = widget.initialTab.clamp(0, _tabs.length - 1);
    _tabController = TabController(length: _tabs.length, vsync: this, initialIndex: index);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final greeting = _getGreeting();
    final displayName = (user?.name.trim().isNotEmpty == true
            ? user!.name.trim()
            : user?.email.trim()) ??
        'Admin';
    final firstName = displayName.split(' ').first;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good $greeting!',
              style: theme.textTheme.titleMedium,
            ),
            Text(
              firstName,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: [
            for (final tab in _tabs)
              Tab(
                text: tab.title,
                icon: Icon(tab.icon),
              ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _DepartmentsTab(),
          _SectionsTab(),
          _SubjectsTab(),
          _PeriodsTab(),
        ],
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
}

class _DepartmentsTab extends ConsumerWidget {
  const _DepartmentsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final departmentsAsync = ref.watch(departmentsProvider);

    return _TabScaffold(
      title: 'Department Overview',
      description: 'Manage institutional departments, assign heads, and maintain program metadata.',
      primaryActionLabel: 'Manage Departments',
      onPrimaryAction: () => GoRouter.of(context).go('/admin-dashboard/departments'),
      trailingActions: [
        IconButton(
          tooltip: 'Create Department',
          icon: const Icon(Icons.add_business),
          onPressed: () {
            GoRouter.of(context).go('/admin-dashboard/departments');
          },
        ),
      ],
      child: departmentsAsync.when(
        data: (departments) {
          if (departments.isEmpty) {
            return const _EmptyPlaceholder(message: 'No departments yet. Tap "Manage Departments" to create one.');
          }

          final preview = departments.take(5).toList();
          return ListView.separated(
            itemCount: preview.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final Department department = preview[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    department.name.characters.take(2).toString().toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(department.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (department.code != null) Text('Code: ${department.code}'),
                    if (department.hodName != null) Text('HOD: ${department.hodName}'),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => GoRouter.of(context).go('/admin-dashboard/departments'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorPlaceholder(
          message: 'Failed to load departments',
          details: error.toString(),
          onRetry: () => ref.invalidate(departmentsProvider),
        ),
      ),
    );
  }
}

class _SectionsTab extends ConsumerWidget {
  const _SectionsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectionsAsync = ref.watch(sectionsProvider(const SectionFilters()));

    return _TabScaffold(
      title: 'Section Directory',
      description: 'View academic sections across departments, and jump into full management for detailed CRUD.',
      primaryActionLabel: 'Manage Sections',
      onPrimaryAction: () => GoRouter.of(context).go('/admin-dashboard/academics/sections'),
      trailingActions: [
        IconButton(
          tooltip: 'Create Section',
          icon: const Icon(Icons.add),
          onPressed: () => GoRouter.of(context).go('/admin-dashboard/academics/sections'),
        ),
      ],
      child: sectionsAsync.when(
        data: (sections) {
          if (sections.isEmpty) {
            return const _EmptyPlaceholder(message: 'No sections found. Use "Manage Sections" to create one.');
          }

          final preview = sections.take(5).toList();
          return ListView.separated(
            itemCount: preview.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final Section section = preview[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text('Y${section.year}'),
                ),
                title: Text(section.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Department: ${section.departmentName ?? section.departmentId}'),
                    if (section.semester != null && section.semester!.isNotEmpty)
                      Text('Semester: ${section.semester}'),
                    Text('Students: ${section.totalStudents} / ${section.maxCapacity}'),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => GoRouter.of(context).go('/admin-dashboard/academics/sections'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorPlaceholder(
          message: 'Failed to load sections',
          details: error.toString(),
          onRetry: () => ref.invalidate(sectionsProvider(const SectionFilters())),
        ),
      ),
    );
  }
}

class _SubjectsTab extends ConsumerWidget {
  const _SubjectsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(subjectsProvider(const SubjectFilters()));

    return _TabScaffold(
      title: 'Subject Catalogue',
      description: 'Maintain subject metadata, assign semesters, and keep curriculum consistent.',
      primaryActionLabel: 'Manage Subjects',
      onPrimaryAction: () => GoRouter.of(context).go('/admin-dashboard/subjects'),
      trailingActions: [
        IconButton(
          tooltip: 'Create Subject',
          icon: const Icon(Icons.add),
          onPressed: () => GoRouter.of(context).go('/admin-dashboard/subjects'),
        ),
      ],
      child: subjectsAsync.when(
        data: (subjects) {
          if (subjects.isEmpty) {
            return const _EmptyPlaceholder(message: 'No subjects available. Jump into "Manage Subjects" to add one.');
          }

          final preview = subjects.take(5).toList();
          return ListView.separated(
            itemCount: preview.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final Subject subject = preview[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    subject.code.length >= 2
                        ? subject.code.substring(0, 2).toUpperCase()
                        : subject.code.toUpperCase(),
                  ),
                ),
                title: Text(subject.name),
                subtitle: Text('Code ${subject.code} • Semester ${subject.semester} • Credits ${subject.credits}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => GoRouter.of(context).go('/admin-dashboard/subjects'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorPlaceholder(
          message: 'Failed to load subjects',
          details: error.toString(),
          onRetry: () => ref.invalidate(subjectsProvider(const SubjectFilters())),
        ),
      ),
    );
  }
}

class _PeriodsTab extends ConsumerWidget {
  const _PeriodsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final periodsAsync = ref.watch(periodConfigurationProvider);

    return _TabScaffold(
      title: 'Period Configuration',
      description: 'Review institution-wide period timings and configure schedule templates.',
      primaryActionLabel: 'Manage Periods',
      onPrimaryAction: () => GoRouter.of(context).go('/admin-dashboard/academics/periods'),
      trailingActions: [
        IconButton(
          tooltip: 'Edit Configuration',
          icon: const Icon(Icons.edit_calendar),
          onPressed: () => GoRouter.of(context).go('/admin-dashboard/academics/periods'),
        ),
      ],
      child: periodsAsync.when(
        data: (periods) {
          if (periods.isEmpty) {
            return const _EmptyPlaceholder(message: 'No period configuration found. Use "Manage Periods" to set it up.');
          }

          final preview = periods.take(6).toList();
          return ListView.separated(
            itemCount: preview.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final period = preview[index];
              final label = _readString(period, ['name', 'label', 'title']) ?? 'Period ${index + 1}';
              final start = _readString(period, ['start_time', 'startTime', 'start']) ?? '--';
              final end = _readString(period, ['end_time', 'endTime', 'end']) ?? '--';
              final duration = _readString(period, ['duration', 'length']);

              final subtitle = duration != null && duration.isNotEmpty
                  ? '$start → $end • $duration'
                  : '$start → $end';

              return ListTile(
                leading: CircleAvatar(
                  child: Text('${index + 1}'),
                ),
                title: Text(label),
                subtitle: Text(subtitle),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => GoRouter.of(context).go('/admin-dashboard/academics/periods'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorPlaceholder(
          message: 'Failed to load period configuration',
          details: error.toString(),
          onRetry: () => ref.invalidate(periodConfigurationProvider),
        ),
      ),
    );
  }

  static String? _readString(Map<String, dynamic> data, List<String> candidates) {
    for (final key in candidates) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}

class _TabScaffold extends StatelessWidget {
  const _TabScaffold({
    required this.title,
    required this.description,
    required this.child,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    this.trailingActions = const [],
  });

  final String title;
  final String description;
  final Widget child;
  final String primaryActionLabel;
  final VoidCallback onPrimaryAction;
  final List<Widget> trailingActions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              ...trailingActions,
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onPrimaryAction,
            icon: const Icon(Icons.open_in_new),
            label: Text(primaryActionLabel),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                border: Border.all(color: theme.dividerColor.withOpacity(0.2)),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorPlaceholder extends StatelessWidget {
  const _ErrorPlaceholder({
    required this.message,
    required this.details,
    required this.onRetry,
  });

  final String message;
  final String details;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              details,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AcademicsTabConfig {
  const _AcademicsTabConfig({required this.title, required this.icon});

  final String title;
  final IconData icon;
}
