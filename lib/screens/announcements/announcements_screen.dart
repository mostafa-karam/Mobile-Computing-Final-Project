import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/announcement.dart';
import '../../providers/announcements_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validators.dart';
import '../../widgets/announcement_card.dart';
import '../../widgets/state_views.dart';

/// Screen 5: Live Campus Announcements synced in real time with Firebase
/// Realtime Database (`/announcements`).
class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  Future<void> _showAnnouncementDialog(
    BuildContext context, {
    Announcement? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController(text: existing?.title ?? '');
    final bodyController = TextEditingController(text: existing?.body ?? '');
    final provider = context.read<AnnouncementsProvider>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'Publish Announcement' : 'Edit Announcement'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Library Extended Hours',
                  ),
                  validator: (val) => Validators.validateRequiredField(
                    val,
                    fieldLabel: 'Title',
                    minLength: 3,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: bodyController,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Message Body',
                    hintText: 'Write the full campus notice...',
                  ),
                  validator: (val) => Validators.validateRequiredField(
                    val,
                    fieldLabel: 'Body',
                    minLength: 5,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(dialogContext).pop(true);
              }
            },
            child: Text(existing == null ? 'Publish' : 'Save'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      titleController.dispose();
      bodyController.dispose();
      return;
    }

    final ok = existing == null
        ? await provider.createAnnouncement(
            title: titleController.text.trim(),
            body: bodyController.text.trim(),
          )
        : await provider.updateAnnouncement(
            existing.copyWith(
              title: titleController.text.trim(),
              body: bodyController.text.trim(),
              timestamp: DateTime.now(),
            ),
          );

    titleController.dispose();
    bodyController.dispose();

    if (ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null ? 'Announcement published.' : 'Announcement updated.',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Announcement item,
  ) async {
    final provider = context.read<AnnouncementsProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Announcement?'),
        content: Text('Delete "${item.title}" for all students?'),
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
    if (confirmed != true || !context.mounted) return;
    await provider.deleteAnnouncement(item.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<AnnouncementsProvider>();
    final isAdmin = auth.isAdmin;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.sensors_rounded,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isAdmin
                          ? 'Real-time Firebase RTDB stream • Admin write access enabled'
                          : 'Real-time Firebase RTDB stream • Updates automatically without refresh',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (provider.isLoading) {
                  return const LoadingStateView(
                    message: 'Listening for live campus announcements...',
                  );
                }
                if (provider.errorMessage != null &&
                    provider.announcements.isEmpty) {
                  return ErrorStateView(
                    title: 'Could Not Load Announcements',
                    message: provider.errorMessage!,
                    onRetry: () => provider.subscribe(),
                  );
                }
                if (provider.announcements.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.campaign_outlined,
                    title: 'No Campus Announcements',
                    subtitle:
                        'New notices posted by university administration appear here instantly.',
                    actionLabel: isAdmin ? 'Publish Notice' : null,
                    onAction: isAdmin
                        ? () => _showAnnouncementDialog(context)
                        : null,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: provider.announcements.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = provider.announcements[index];
                    return AnnouncementCard(
                      announcement: item,
                      showAdminActions: isAdmin,
                      onEdit: isAdmin
                          ? () => _showAnnouncementDialog(context, existing: item)
                          : null,
                      onDelete: isAdmin
                          ? () => _confirmDelete(context, item)
                          : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: provider.isMutating
                  ? null
                  : () => _showAnnouncementDialog(context),
              icon: const Icon(Icons.add_alert_rounded),
              label: const Text('Post Notice'),
            )
          : null,
    );
  }
}
