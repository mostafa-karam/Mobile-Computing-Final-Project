import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/campus_config.dart';
import '../../providers/weather_provider.dart';
import '../../utils/date_time_utils.dart';
import '../../widgets/section_header.dart';
import '../../widgets/weather_card.dart';

/// Screen 6: Campus Information & Live Weather powered by Open-Meteo REST API.
class CampusInfoScreen extends StatelessWidget {
  const CampusInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weatherProvider = context.watch<WeatherProvider>();
    final weather = weatherProvider.weather;

    return RefreshIndicator(
      onRefresh: () => weatherProvider.fetchWeather(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          SectionHeader(
            title: 'Live Campus Weather',
            subtitle:
                'Coordinates: ${CampusConfig.latitude.toStringAsFixed(4)}, ${CampusConfig.longitude.toStringAsFixed(4)}',
            actionLabel: 'Refresh',
            onAction: weatherProvider.isLoading
                ? null
                : () => weatherProvider.fetchWeather(),
          ),
          const SizedBox(height: 10),
          WeatherCard(
            weather: weather,
            isLoading: weatherProvider.isLoading,
            errorMessage: weatherProvider.errorMessage,
            onRetry: () => weatherProvider.fetchWeather(),
          ),
          if (weather != null && weather.forecast.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Upcoming Campus Forecast',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < weather.forecast.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        WeatherCard.iconForCondition(
                          weather.forecast[i].conditionKind,
                        ),
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(
                        i == 0
                            ? 'Today (${DateTimeUtils.formatShortDate(weather.forecast[i].date)})'
                            : DateTimeUtils.formatShortDate(
                                weather.forecast[i].date,
                              ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(weather.forecast[i].conditionLabel),
                      trailing: Text(
                        '${weather.forecast[i].maxTempC.round()}° / ${weather.forecast[i].minTempC.round()}°C',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Campus Facilities & Hours',
            subtitle: CampusConfig.campusName,
          ),
          const SizedBox(height: 10),
          ...CampusConfig.facilities.map(
            (facility) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        facility.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        facility.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              facility.hours,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: theme.colorScheme.tertiary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              facility.location,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Emergency & Support Directory',
            subtitle: 'Verified campus contacts',
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0;
                    i < CampusConfig.emergencyContacts.length;
                    i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      foregroundColor: theme.colorScheme.onSecondaryContainer,
                      child: const Icon(Icons.support_agent_rounded),
                    ),
                    title: Text(
                      CampusConfig.emergencyContacts[i].label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${CampusConfig.emergencyContacts[i].value}\n${CampusConfig.emergencyContacts[i].note}',
                    ),
                    isThreeLine: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
