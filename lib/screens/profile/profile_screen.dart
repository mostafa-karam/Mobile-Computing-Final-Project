import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../providers/auth_provider.dart';
import '../../utils/date_time_utils.dart';
import '../../utils/validators.dart';
import '../../widgets/campus_avatar.dart';
import '../../widgets/state_views.dart';

/// Screen 7: User Profile screen backed by Firestore `users/{uid}`.
///
/// Displays the student's `photoUrl` (with automatic initials fallback when
/// empty or when image loading fails), `name`, `email`, and `createdAt`, and
/// allows editing `name` and `photoUrl`.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _photoUrlController = TextEditingController();
  String? _lastSyncedUid;
  String? _lastSyncedName;
  String? _lastSyncedPhoto;

  @override
  void dispose() {
    _nameController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  void _syncControllers(AuthProvider auth) {
    final profile = auth.profile;
    if (profile == null) return;
    if (_lastSyncedUid != profile.uid ||
        _lastSyncedName != profile.name ||
        _lastSyncedPhoto != profile.photoUrl) {
      _lastSyncedUid = profile.uid;
      _lastSyncedName = profile.name;
      _lastSyncedPhoto = profile.photoUrl;
      _nameController.text = profile.name;
      _photoUrlController.text = profile.photoUrl;
    }
  }

  Future<void> _saveProfile(AuthProvider auth) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await auth.updateProfile(
      name: _nameController.text.trim(),
      photoUrl: _photoUrlController.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated in Firestore.')),
      );
    } else if (auth.profileError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.profileError!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    _syncControllers(auth);

    if (auth.isProfileLoading && auth.profile == null) {
      return const LoadingStateView(message: 'Loading user profile...');
    }

    final profile = auth.profile;
    final previewInitials = profile?.initials ??
        (_nameController.text.trim().isNotEmpty
            ? _nameController.text.trim()[0].toUpperCase()
            : 'S');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        if (auth.isPreviewMode) ...[
          const PreviewModeBanner(),
          const SizedBox(height: 14),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CampusAvatar(
                  photoUrl: _photoUrlController.text,
                  initials: previewInitials,
                  radius: 44,
                ),
                const SizedBox(height: 14),
                Text(
                  profile?.name.isNotEmpty == true
                      ? profile!.name
                      : (auth.authUser?.displayName ?? 'Campus Student'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile?.email ?? auth.authUser?.email ?? '',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.verified_user_outlined, size: 16),
                      label: Text(
                        auth.isAdmin ? 'Campus Admin' : 'Student Account',
                      ),
                    ),
                    if (profile != null)
                      Chip(
                        avatar: const Icon(Icons.calendar_today_outlined, size: 16),
                        label: Text(
                          'Joined ${DateTimeUtils.formatMemberSince(profile.createdAt)}',
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (auth.profileError != null) ...[
          const SizedBox(height: 12),
          ErrorStateView(
            compact: true,
            title: 'Profile Sync Notice',
            message: auth.profileError!,
            onRetry: () => auth.refreshProfile(),
          ),
        ],
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Edit Profile',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Updates your Firestore users/{uid} document. Photos use an external image URL (never Firebase Storage).',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: Validators.validateName,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _photoUrlController,
                    keyboardType: TextInputType.url,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Profile Photo URL',
                      hintText: 'https://example.com/photo.jpg',
                      helperText:
                          'Leave blank or use initials fallback if an image fails to load.',
                      prefixIcon: const Icon(Icons.image_outlined),
                      suffixIcon: _photoUrlController.text.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear photo URL',
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                setState(() => _photoUrlController.clear());
                              },
                            )
                          : null,
                    ),
                    validator: Validators.validateOptionalImageUrl,
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: auth.isBusy ? null : () => _saveProfile(auth),
                    icon: auth.isBusy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Save Profile Changes'),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
          icon: const Icon(Icons.settings_outlined),
          label: const Text('Open App Settings & Theme'),
        ),
      ],
    );
  }
}
