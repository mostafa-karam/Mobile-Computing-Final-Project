import 'package:flutter/material.dart';

import '../config/campus_config.dart';
import '../models/weather_info.dart';
import '../utils/date_time_utils.dart';
import 'state_views.dart';

/// Displays live campus weather fetched from Open-Meteo, including loading,
/// error, and retry states.
class WeatherCard extends StatelessWidget {
  const WeatherCard({
    super.key,
    required this.weather,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    this.onTapDetails,
  });

  final WeatherInfo? weather;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final VoidCallback? onTapDetails;

  static IconData iconForCondition(
    WeatherConditionKind kind, {
    bool isDay = true,
  }) {
    return switch (kind) {
      WeatherConditionKind.clear =>
        isDay ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded,
      WeatherConditionKind.partlyCloudy => Icons.wb_cloudy_rounded,
      WeatherConditionKind.cloudy => Icons.cloud_rounded,
      WeatherConditionKind.fog => Icons.foggy,
      WeatherConditionKind.drizzle => Icons.grain_rounded,
      WeatherConditionKind.rain => Icons.umbrella_rounded,
      WeatherConditionKind.snow => Icons.ac_unit_rounded,
      WeatherConditionKind.thunderstorm => Icons.thunderstorm_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isLoading && weather == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Fetching live weather for ${CampusConfig.campusCity}...',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (errorMessage != null && weather == null) {
      return ErrorStateView(
        compact: true,
        title: 'Campus Weather Unavailable',
        message: errorMessage!,
        onRetry: onRetry,
      );
    }

    final current = weather;
    if (current == null) {
      return ErrorStateView(
        compact: true,
        title: 'Weather Not Loaded',
        message: 'Tap retry to fetch live campus weather.',
        onRetry: onRetry,
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTapDetails,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primaryContainer.withValues(alpha: 0.55),
                theme.colorScheme.tertiaryContainer.withValues(alpha: 0.35),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      iconForCondition(current.conditionKind, isDay: current.isDay),
                      size: 34,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${current.temperatureC.round()}°C • ${current.conditionLabel}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${CampusConfig.campusName} (${CampusConfig.campusCity})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh weather',
                    onPressed: isLoading ? null : onRetry,
                    icon: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _MetricChip(
                    icon: Icons.thermostat_rounded,
                    label: 'Feels ${current.apparentTemperatureC.round()}°C',
                  ),
                  _MetricChip(
                    icon: Icons.water_drop_outlined,
                    label: 'Humidity ${current.humidityPercent}%',
                  ),
                  _MetricChip(
                    icon: Icons.air_rounded,
                    label: '${current.windSpeedKmh.toStringAsFixed(1)} km/h',
                  ),
                ],
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Refresh failed: $errorMessage',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                'Live via Open-Meteo • Updated ${DateTimeUtils.formatTimeOnly(current.fetchedAt)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
