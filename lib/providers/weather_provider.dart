import 'package:flutter/foundation.dart';

import '../models/weather_info.dart';
import '../services/weather_service.dart';

/// Manages live campus weather state from the Open-Meteo REST API.
class WeatherProvider extends ChangeNotifier {
  WeatherProvider({required this._weatherService});

  final WeatherService _weatherService;

  WeatherInfo? _weather;
  bool _isLoading = false;
  String? _errorMessage;

  WeatherInfo? get weather => _weather;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchWeather() async {
    if (_isLoading) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _weather = await _weatherService.fetchCampusWeather();
      _isLoading = false;
      notifyListeners();
    } on WeatherServiceException catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Unexpected error loading campus weather: $e';
      notifyListeners();
    }
  }
}
