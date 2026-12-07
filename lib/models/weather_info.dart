/// Broad weather condition categories mapped from WMO weather codes.
enum WeatherConditionKind {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  thunderstorm,
}

/// Forecast for a single upcoming day returned by Open-Meteo.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.maxTempC,
    required this.minTempC,
  });

  final DateTime date;
  final int weatherCode;
  final double maxTempC;
  final double minTempC;

  String get conditionLabel => WeatherInfo.describeWmoCode(weatherCode);
  WeatherConditionKind get conditionKind => WeatherInfo.classifyWmoCode(weatherCode);
}

/// Live campus weather model parsed from the Open-Meteo REST API JSON response.
class WeatherInfo {
  const WeatherInfo({
    required this.temperatureC,
    required this.apparentTemperatureC,
    required this.humidityPercent,
    required this.windSpeedKmh,
    required this.precipitationMm,
    required this.weatherCode,
    required this.isDay,
    required this.observedAt,
    required this.fetchedAt,
    required this.forecast,
  });

  final double temperatureC;
  final double apparentTemperatureC;
  final int humidityPercent;
  final double windSpeedKmh;
  final double precipitationMm;
  final int weatherCode;
  final bool isDay;
  final DateTime observedAt;
  final DateTime fetchedAt;
  final List<DailyForecast> forecast;

  String get conditionLabel => describeWmoCode(weatherCode);
  WeatherConditionKind get conditionKind => classifyWmoCode(weatherCode);

  /// Parses an Open-Meteo `/v1/forecast` JSON payload.
  ///
  /// Throws a [FormatException] if expected fields are missing or malformed.
  factory WeatherInfo.fromOpenMeteoJson(
    Map<String, dynamic> json, {
    DateTime? fetchedAt,
  }) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Missing "current" object in weather response.');
    }

    final temp = (current['temperature_2m'] as num?)?.toDouble();
    final apparent = (current['apparent_temperature'] as num?)?.toDouble();
    final humidity = (current['relative_humidity_2m'] as num?)?.toInt();
    final wind = (current['wind_speed_10m'] as num?)?.toDouble();
    final precip = (current['precipitation'] as num?)?.toDouble() ?? 0.0;
    final code = (current['weather_code'] as num?)?.toInt();
    final isDayRaw = (current['is_day'] as num?)?.toInt() ?? 1;
    final timeRaw = current['time'] as String?;

    if (temp == null || code == null) {
      throw const FormatException('Incomplete current weather fields in response.');
    }

    final dailyList = <DailyForecast>[];
    final daily = json['daily'];
    if (daily is Map<String, dynamic>) {
      final dates = (daily['time'] as List?) ?? const [];
      final codes = (daily['weather_code'] as List?) ?? const [];
      final maxTemps = (daily['temperature_2m_max'] as List?) ?? const [];
      final minTemps = (daily['temperature_2m_min'] as List?) ?? const [];

      final count = [
        dates.length,
        codes.length,
        maxTemps.length,
        minTemps.length,
      ].reduce((a, b) => a < b ? a : b);

      for (var i = 0; i < count; i++) {
        final parsedDate = DateTime.tryParse(dates[i].toString());
        final dayCode = (codes[i] as num?)?.toInt();
        final maxT = (maxTemps[i] as num?)?.toDouble();
        final minT = (minTemps[i] as num?)?.toDouble();
        if (parsedDate != null && dayCode != null && maxT != null && minT != null) {
          dailyList.add(
            DailyForecast(
              date: parsedDate,
              weatherCode: dayCode,
              maxTempC: maxT,
              minTempC: minT,
            ),
          );
        }
      }
    }

    return WeatherInfo(
      temperatureC: temp,
      apparentTemperatureC: apparent ?? temp,
      humidityPercent: humidity ?? 0,
      windSpeedKmh: wind ?? 0.0,
      precipitationMm: precip,
      weatherCode: code,
      isDay: isDayRaw == 1,
      observedAt: timeRaw != null ? (DateTime.tryParse(timeRaw) ?? DateTime.now()) : DateTime.now(),
      fetchedAt: fetchedAt ?? DateTime.now(),
      forecast: dailyList,
    );
  }

  /// Human-readable description for WMO weather interpretation codes.
  static String describeWmoCode(int code) {
    return switch (code) {
      0 => 'Clear Sky',
      1 => 'Mainly Clear',
      2 => 'Partly Cloudy',
      3 => 'Overcast',
      45 || 48 => 'Foggy',
      51 || 53 || 55 => 'Light Drizzle',
      56 || 57 => 'Freezing Drizzle',
      61 || 63 || 65 => 'Rain',
      66 || 67 => 'Freezing Rain',
      71 || 73 || 75 || 77 => 'Snow',
      80 || 81 || 82 => 'Rain Showers',
      85 || 86 => 'Snow Showers',
      95 || 96 || 99 => 'Thunderstorm',
      _ => 'Variable Conditions',
    };
  }

  static WeatherConditionKind classifyWmoCode(int code) {
    if (code == 0 || code == 1) return WeatherConditionKind.clear;
    if (code == 2) return WeatherConditionKind.partlyCloudy;
    if (code == 3) return WeatherConditionKind.cloudy;
    if (code == 45 || code == 48) return WeatherConditionKind.fog;
    if (code >= 51 && code <= 57) return WeatherConditionKind.drizzle;
    if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) {
      return WeatherConditionKind.rain;
    }
    if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
      return WeatherConditionKind.snow;
    }
    if (code >= 95) return WeatherConditionKind.thunderstorm;
    return WeatherConditionKind.partlyCloudy;
  }
}
