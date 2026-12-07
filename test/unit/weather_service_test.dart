import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_campus/providers/weather_provider.dart';
import 'package:smart_campus/services/weather_service.dart';

void main() {
  final sampleResponse = <String, dynamic>{
    'current': {
      'time': '2026-12-07T11:00',
      'temperature_2m': 21.5,
      'relative_humidity_2m': 52,
      'apparent_temperature': 21.0,
      'is_day': 1,
      'precipitation': 0.0,
      'weather_code': 1,
      'wind_speed_10m': 11.2,
    },
    'daily': {
      'time': ['2026-12-07', '2026-12-08', '2026-12-09'],
      'weather_code': [1, 2, 61],
      'temperature_2m_max': [24.0, 22.0, 19.5],
      'temperature_2m_min': [13.0, 12.5, 11.0],
    },
  };

  group('WeatherService (Open-Meteo HTTP client)', () {
    test('fetches and parses live Open-Meteo JSON successfully', () async {
      final client = MockClient((request) async {
        expect(request.url.host, 'api.open-meteo.com');
        expect(request.url.path, '/v1/forecast');
        return http.Response(jsonEncode(sampleResponse), 200);
      });

      final service = WeatherService(client: client);
      final weather = await service.fetchCampusWeather();
      expect(weather.temperatureC, 21.5);
      expect(weather.conditionLabel, 'Mainly Clear');
      expect(weather.forecast.length, 3);
    });

    test('throws WeatherServiceException on HTTP 500', () async {
      final client = MockClient((_) async => http.Response('Server Error', 500));
      final service = WeatherService(client: client);

      expect(
        () => service.fetchCampusWeather(),
        throwsA(isA<WeatherServiceException>()),
      );
    });

    test('throws network WeatherServiceException on SocketException', () async {
      final client = MockClient((_) async {
        throw const SocketException('No route to host');
      });
      final service = WeatherService(client: client);

      await expectLater(
        service.fetchCampusWeather(),
        throwsA(
          isA<WeatherServiceException>()
              .having((e) => e.isNetworkError, 'isNetworkError', isTrue),
        ),
      );
    });
  });

  group('WeatherProvider state & retry handling', () {
    test('transitions from error to success when retried', () async {
      var attempt = 0;
      final client = MockClient((_) async {
        attempt++;
        if (attempt == 1) {
          throw const SocketException('Offline');
        }
        return http.Response(jsonEncode(sampleResponse), 200);
      });

      final provider = WeatherProvider(
        weatherService: WeatherService(client: client),
      );

      await provider.fetchWeather();
      expect(provider.weather, isNull);
      expect(provider.errorMessage, isNotNull);
      expect(provider.isLoading, isFalse);

      await provider.fetchWeather();
      expect(provider.errorMessage, isNull);
      expect(provider.weather, isNotNull);
      expect(provider.weather!.temperatureC, 21.5);
    });
  });
}
