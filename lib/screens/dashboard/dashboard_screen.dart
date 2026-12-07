import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../providers/announcements_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/weather_provider.dart';
import '../../utils/date_time_utils.dart';
import '../../widgets/announcement_card.dart';
import '../../widgets/campus_avatar.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';
import '../../widgets/weather_card.dart';

/// Screen 3: Home Dashboard summarizing user identity, today's offline classes,
/// latest live announcements, campus weather, and quick navigation actions.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onSelectTab,
  });

  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final schedule = context.watch<ScheduleProvider>();
    final announcements = context.watch<AnnouncementsProvider>();
    final weather = context.watch<WeatherProvider>();

    final profile = auth.profile;
    final displayName = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : (auth.authUser?.displayName.isNotEmpty ?? false)
            ? auth.authUser!.displayName
            : 'Campus Student';
    final initials = profile?.initials ??
        (displayName.isNotEmpty ? displayName[0].toUpperCase() : 'S');
    final todayClasses = schedule.todayClasses;
    final latestAnnouncements = announcements.announcements.take(2).toList();

    return RefreshIndicator(
      onRefresh: () async {
        schedule.loadClasses();
        await Future.wait([
          weather.fetchWeather(),
          auth.refreshProfile(),
        ]);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          if (auth.isPreviewMode) ...[
            const PreviewModeBanner(),
            const SizedBox(height: 14),
          ],
          _WelcomeCard(
            displayName: displayName,
            email: profile?.email ?? auth.authUser?.email ?? '',
            photoUrl: profile?.photoUrl ?? '',
            initials: initials,
            todayCount: todayClasses.length,
            todayWeekday: schedule.todayWeekday,
            onTapProfile: () => onSelectTab(4),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: 'Quick Navigation',
            subtitle: 'Jump straight to core campus services',
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = constraints.maxWidth > 540
                  ? (constraints.maxWidth - 30) / 4
                  : (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _QuickActionTile(
                    width: tileWidth,
                    icon: Icons.calendar_month_rounded,
                    label: 'Schedule',
                    subtitle: '${schedule.allClasses.length} saved',
                    color: theme.colorScheme.primary,
                    onTap: () => onSelectTab(1),
                  ),
                  _QuickActionTile(
                    width: tileWidth,
                    icon: Icons.campaign_rounded,
                    label: 'Notices',
                    subtitle: '${announcements.announcements.length} live',
                    color: theme.colorScheme.secondary,
                    onTap: () => onSelectTab(2),
                  ),
                  _QuickActionTile(
                    width: tileWidth,
                    icon: Icons.wb_sunny_rounded,
                    label: 'Campus Info',
                    subtitle: 'Weather & hours',
                    color: theme.colorScheme.tertiary,
                    onTap: () => onSelectTab(3),
                  ),
                  _QuickActionTile(
                    width: tileWidth,
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    subtitle: 'Theme & account',
                    color: theme.colorScheme.primary,
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.settings,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Campus Weather',
            subtitle: 'Live Open-Meteo REST API',
            actionLabel: 'Forecast',
            onAction: () => onSelectTab(3),
          ),
          const SizedBox(height: 10),
          WeatherCard(
            weather: weather.weather,
            isLoading: weather.isLoading,
            errorMessage: weather.errorMessage,
            onRetry: () => weather.fetchWeather(),
            onTapDetails: () => onSelectTab(3),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: "Today's Classes (${schedule.todayWeekday})",
            subtitle: 'Stored offline in Hive',
            actionLabel: 'Full Schedule',
            onAction: () => onSelectTab(1),
          ),
          const SizedBox(height: 10),
          if (todayClasses.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No classes scheduled for ${schedule.todayWeekday}. '
                        'Open Schedule to add or review your weekly courses.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...todayClasses.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      foregroundColor: theme.colorScheme.onPrimaryContainer,
                      child: const Icon(Icons.class_rounded),
                    ),
                    title: Text(
                      item.courseName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('${item.time} • Room ${item.room}'),
                    ),
                    onTap: () => onSelectTab(1),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          SectionHeader(
            title: 'Latest Announcements',
            subtitle: 'Live Firebase Realtime Database feed',
            actionLabel: 'View All',
            onAction: () => onSelectTab(2),
          ),
          const SizedBox(height: 10),
          if (announcements.isLoading)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: LoadingStateView(message: 'Syncing live announcements...'),
              ),
            )
          else if (announcements.errorMessage != null)
            ErrorStateView(
              compact: true,
              title: 'Announcements Unavailable',
              message: announcements.errorMessage!,
              onRetry: () => announcements.subscribe(),
            )
          else if (latestAnnouncements.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No campus announcements posted yet.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...latestAnnouncements.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnnouncementCard(
                  announcement: item,
                  maxBodyLines: 3,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.initials,
    required this.todayCount,
    required this.todayWeekday,
    required this.onTapProfile,
  });

  final String displayName;
  final String email;
  final String photoUrl;
  final String initials;
  final int todayCount;
  final String todayWeekday;
  final VoidCallback onTapProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTapProfile,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.primary.withValues(alpha: 0.85),
              ],
            ),
          ),
          child: Row(
            children: [
              CampusAvatar(
                photoUrl: photoUrl,
                initials: initials,
                radius: 28,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back,',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                    Text(
                      displayName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email.isNotEmpty
                          ? email
                          : DateTimeUtils.formatShortDate(DateTime.now()),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$todayCount ${todayCount == 1 ? 'class' : 'classes'} today ($todayWeekday)',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.width,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final double width;
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
