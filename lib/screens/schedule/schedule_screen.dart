import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/schedule_item.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/date_time_utils.dart';
import '../../widgets/schedule_form_sheet.dart';
import '../../widgets/state_views.dart';

/// Screen 4: Offline Class Schedule powered 100% by Hive.
///
/// Works completely independently of Firebase and internet connectivity, and can
/// be accessed both inside the authenticated shell and directly from Login in
/// airplane mode.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({
    super.key,
    this.standalone = false,
  });

  final bool standalone;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  String _selectedFilter = 'All';

  Future<void> _openAddDialog(ScheduleProvider provider) async {
    final initialDay =
        _selectedFilter == 'All' ? provider.todayWeekday : _selectedFilter;
    final result = await showScheduleFormSheet(
      context,
      initialDay: initialDay,
    );
    if (result == null || !mounted) return;

    final ok = await provider.addClass(
      courseName: result.courseName,
      day: result.day,
      time: result.time,
      room: result.room,
    );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added "${result.courseName}" to ${result.day}.')),
      );
    }
  }

  Future<void> _openEditDialog(
    ScheduleProvider provider,
    ScheduleItem item,
  ) async {
    final result = await showScheduleFormSheet(
      context,
      existing: item,
    );
    if (result == null || !mounted) return;

    final ok = await provider.updateClass(
      item.copyWith(
        courseName: result.courseName,
        day: result.day,
        time: result.time,
        room: result.room,
      ),
    );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated "${result.courseName}".')),
      );
    }
  }

  Future<void> _confirmDelete(
    ScheduleProvider provider,
    ScheduleItem item,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Class?'),
        content: Text(
          'Remove "${item.courseName}" (${item.day} at ${item.time}) from your offline schedule?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final ok = await provider.deleteClass(item.id);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed "${item.courseName}".')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<ScheduleProvider>();

    final filterOptions = ['All', ...DateTimeUtils.weekdays];
    final grouped = provider.groupedByWeekday;
    final visibleEntries = _selectedFilter == 'All'
        ? grouped.entries.toList()
        : [
            if (provider.classesForDay(_selectedFilter).isNotEmpty)
              MapEntry(_selectedFilter, provider.classesForDay(_selectedFilter)),
          ];

    final body = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.offline_pin_rounded,
                  size: 20,
                  color: theme.colorScheme.onTertiaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Stored locally with Hive • Works 100% offline in airplane mode',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: filterOptions.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final day = filterOptions[index];
              final isToday = day == provider.todayWeekday;
              final count = day == 'All'
                  ? provider.allClasses.length
                  : provider.classesForDay(day).length;
              return ChoiceChip(
                selected: _selectedFilter == day,
                label: Text(
                  isToday ? '$day (Today) • $count' : '$day • $count',
                ),
                onSelected: (_) => setState(() => _selectedFilter = day),
              );
            },
          ),
        ),
        Expanded(
          child: Builder(
            builder: (context) {
              if (provider.isLoading) {
                return const LoadingStateView(
                  message: 'Loading offline schedule...',
                );
              }
              if (provider.errorMessage != null) {
                return ErrorStateView(
                  title: 'Schedule Error',
                  message: provider.errorMessage!,
                  onRetry: () => provider.loadClasses(),
                );
              }
              if (provider.allClasses.isEmpty) {
                return EmptyStateView(
                  icon: Icons.calendar_today_rounded,
                  title: 'No Classes Saved Yet',
                  subtitle:
                      'Add your lectures and labs here. Everything is stored locally on your device via Hive and works offline.',
                  actionLabel: 'Add First Class',
                  onAction: () => _openAddDialog(provider),
                );
              }
              if (visibleEntries.isEmpty) {
                return EmptyStateView(
                  icon: Icons.event_busy_rounded,
                  title: 'No Classes on $_selectedFilter',
                  subtitle: 'Enjoy your free day or add a session for $_selectedFilter.',
                  actionLabel: 'Add Class for $_selectedFilter',
                  onAction: () => _openAddDialog(provider),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 88),
                itemCount: visibleEntries.length,
                itemBuilder: (context, groupIndex) {
                  final entry = visibleEntries[groupIndex];
                  final isToday = entry.key == provider.todayWeekday;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              entry.key,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (isToday) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'TODAY',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...entry.value.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ScheduleItemCard(
                              item: item,
                              onEdit: () => _openEditDialog(provider, item),
                              onDelete: () => _confirmDelete(provider, item),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );

    if (widget.standalone) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Offline Class Schedule'),
        ),
        body: body,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openAddDialog(provider),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add Class'),
        ),
      );
    }

    return Scaffold(
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddDialog(provider),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Class'),
      ),
    );
  }
}

class _ScheduleItemCard extends StatelessWidget {
  const _ScheduleItemCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final ScheduleItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.menu_book_rounded,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.courseName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.time,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.meeting_room_outlined,
                            size: 16,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Room ${item.room}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit class',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete class',
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
