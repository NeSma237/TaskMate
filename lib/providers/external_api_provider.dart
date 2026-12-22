import 'package:flutter/material.dart';
import '../models/holiday_model.dart';
import '../models/weather_model.dart';
import '../services/external_api_service.dart';

class ExternalApiProvider extends ChangeNotifier {
  final ExternalApiService _apiService;

  CityLocation _selectedCity = CityLocation.defaultCity;
  WeatherReport? _weather;
  bool _weatherLoading = false;
  String? _weatherError;
  ApiErrorType? _weatherErrorType;

  List<CityLocation> _cityResults = [];
  bool _citySearching = false;
  String? _citySearchError;

  String _selectedCountryCode = 'EG';
  List<PublicHoliday> _holidays = [];
  bool _holidaysLoading = false;
  String? _holidaysError;
  ApiErrorType? _holidaysErrorType;

  ExternalApiProvider({ExternalApiService? apiService})
      : _apiService = apiService ?? ExternalApiService();

  CityLocation get selectedCity => _selectedCity;
  WeatherReport? get weather => _weather;
  bool get weatherLoading => _weatherLoading;
  String? get weatherError => _weatherError;
  ApiErrorType? get weatherErrorType => _weatherErrorType;

  List<CityLocation> get cityResults => List.unmodifiable(_cityResults);
  bool get citySearching => _citySearching;
  String? get citySearchError => _citySearchError;

  String get selectedCountryCode => _selectedCountryCode;
  List<PublicHoliday> get holidays => List.unmodifiable(_holidays);
  bool get holidaysLoading => _holidaysLoading;
  String? get holidaysError => _holidaysError;
  ApiErrorType? get holidaysErrorType => _holidaysErrorType;

  static const Map<String, String> supportedCountries = {
    'EG': 'Egypt',
    'SA': 'Saudi Arabia',
    'AE': 'United Arab Emirates',
    'GB': 'United Kingdom',
    'US': 'United States',
    'DE': 'Germany',
  };

  Future<void> loadAll() async {
    await Future.wait([
      loadWeather(),
      loadHolidays(),
    ]);
  }

  Future<void> loadWeather({CityLocation? city}) async {
    if (city != null) {
      _selectedCity = city;
    }
    _weatherLoading = true;
    _weatherError = null;
    _weatherErrorType = null;
    notifyListeners();

    try {
      _weather = await _apiService.fetchWeather(_selectedCity);
    } on ApiException catch (e) {
      _weatherError = e.message;
      _weatherErrorType = e.type;
    } catch (_) {
      _weatherError = 'Could not load weather data. Tap Retry.';
      _weatherErrorType = ApiErrorType.server;
    } finally {
      _weatherLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchCities(String query) async {
    if (query.trim().isEmpty) {
      _cityResults = [];
      _citySearchError = null;
      notifyListeners();
      return;
    }

    _citySearching = true;
    _citySearchError = null;
    notifyListeners();

    try {
      _cityResults = await _apiService.searchCities(query);
    } on ApiException catch (e) {
      _cityResults = [];
      _citySearchError = e.message;
    } catch (_) {
      _cityResults = [];
      _citySearchError = 'Unable to search cities right now.';
    } finally {
      _citySearching = false;
      notifyListeners();
    }
  }

  void clearCitySearch() {
    _cityResults = [];
    _citySearchError = null;
    notifyListeners();
  }

  Future<void> loadHolidays({String? countryCode}) async {
    if (countryCode != null) {
      _selectedCountryCode = countryCode;
    }
    _holidaysLoading = true;
    _holidaysError = null;
    _holidaysErrorType = null;
    notifyListeners();

    try {
      _holidays = await _apiService.fetchUpcomingHolidays(
        countryCode: _selectedCountryCode,
      );
      if (_holidays.isEmpty) {
        _holidaysError =
            'No remaining public holidays this year for ${supportedCountries[_selectedCountryCode] ?? _selectedCountryCode}.';
        _holidaysErrorType = ApiErrorType.empty;
      }
    } on ApiException catch (e) {
      _holidays = [];
      _holidaysError = e.message;
      _holidaysErrorType = e.type;
    } catch (_) {
      _holidays = [];
      _holidaysError = 'Could not load holidays. Tap Retry.';
      _holidaysErrorType = ApiErrorType.server;
    } finally {
      _holidaysLoading = false;
      notifyListeners();
    }
  }
}
