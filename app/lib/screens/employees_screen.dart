import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../data/employee.dart';
import '../state/employees_provider.dart';
import '../widgets/employee_card.dart';

class EmployeesScreen extends StatelessWidget {
  const EmployeesScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<EmployeesProvider>().refresh();
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EmployeesProvider>();

    final Widget body = switch (provider.status) {
      ViewStatus.loading => const Center(child: CircularProgressIndicator()),
      ViewStatus.error => _Message(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load employees',
        message: provider.errorMessage ?? 'Please try again.',
        action: FilledButton.icon(
          onPressed: provider.load,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Retry'),
        ),
      ),
      ViewStatus.empty => RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            _Message(
              icon: Icons.people_outline_rounded,
              title: 'No employees yet',
              message: 'Run the database seeder, then pull down to refresh.',
            ),
          ],
        ),
      ),
      ViewStatus.success => RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: _EmployeeList(provider: provider),
      ),
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Employees')),
      body: body,
    );
  }
}

class _EmployeeList extends StatelessWidget {
  const _EmployeeList({required this.provider});

  final EmployeesProvider provider;

  @override
  Widget build(BuildContext context) {
    final employees = provider.visibleEmployees;
    final summary = provider.summary;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (summary != null) _SummaryRow(summary: summary),
        const SizedBox(height: 12),
        const _Legend(),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final filter in EmployeeFilter.values)
              ChoiceChip(
                label: Text(filter.label),
                selected: provider.filter == filter,
                onSelected: (_) => provider.setFilter(filter),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (employees.isEmpty)
          const _Message(
            icon: Icons.filter_alt_off_outlined,
            title: 'No employees match this filter',
          )
        else
          for (final employee in employees) ...[
            EmployeeCard(key: ValueKey(employee.id), employee: employee),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.summary});

  final EmployeeSummary summary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _Stat(label: 'Total', value: summary.total)),
        const SizedBox(width: 10),
        Expanded(child: _Stat(label: 'Active', value: summary.active)),
        const SizedBox(width: 10),
        Expanded(
          child: _Stat(
            label: '5+ years',
            value: summary.highlighted,
            highlighted: true,
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  final String label;
  final int value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.highlightFill
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: highlighted ? AppColors.highlightInk : null,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: highlighted
                  ? AppColors.highlightInk
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.highlightFill,
            border: Border.all(color: AppColors.highlightBorder, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Green: active, with more than 5 years at the organisation',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: theme.colorScheme.outline),
            const SizedBox(height: 12),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
