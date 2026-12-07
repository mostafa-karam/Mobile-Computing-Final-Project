import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/campus_config.dart';
import '../models/weather_info.dart';

/// Domain exception surfaced to the UI when fetching live campus weather fails.
class WeatherServiceException implements Exception {
  const WeatherServiceException(this.message, {this.isNetworkError = false});

  final String message;
  final bool isNetworkError;

  @override
  String toString() => message;
}

/// Fetches live campus weather data from the Open-Meteo public REST API using
/// `package:http`.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static Uri buildForecastUri({
    double latitude = CampusConfig.latitude,
    double longitude = CampusConfig.longitude,
    String timezone = CampusConfig.timezone,
  }) {
    return Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,apparent_temperature,is_day,precipitation,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'forecast_days': '4',
      'timezone': timezone,
    });
  }

  Future<WeatherInfo> fetchCampusWeather({
    double latitude = CampusConfig.latitude,
    double longitude = CampusConfig.longitude,
    String timezone = CampusConfig.timezone,
  }) async {
    final uri = buildForecastUri(
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
    );

    try {
      final response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) {
        throw WeatherServiceException(
          'Weather server returned HTTP ${response.statusCode}. Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherServiceException(
          'Unexpected response format from the weather service.',
        );
      }

      return WeatherInfo.fromOpenMeteoJson(decoded);
    } on TimeoutException {
      throw const WeatherServiceException(
        'The weather request timed out. Check your connection and retry.',
        isNetworkError: true,
      );
    } on SocketException {
      throw const WeatherServiceException(
        'No internet connection detected. Connect to Wi-Fi or mobile data and retry.',
        isNetworkError: true,
      );
    } on http.ClientException catch (e) {
      throw WeatherServiceException(
        'Unable to reach the weather service (${e.message}).',
        isNetworkError: true,
      );
    } on FormatException catch (e) {
      throw WeatherServiceException(
        'Failed to parse weather data: ${e.message}',
      );
    }
  }
}
