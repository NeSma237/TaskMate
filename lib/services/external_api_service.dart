import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/holiday_model.dart';
import '../models/weather_model.dart';

enum ApiErrorType { offline, timeout, server, empty }

class ApiException implements Exception {
  final ApiErrorType type;
  final String message;

  const ApiException(this.type, this.message);

  @override
  String toString() => message;
}

/// Integrates two live public REST APIs (no API key required):
///   1. Open-Meteo Geocoding + Weather Forecast API
///   2. Nager.Date Public Holidays API
class ExternalApiService {
  final http.Client _client;
  final Duration _timeout;

  ExternalApiService({
    http.Client? client,
    Duration timeout = const Duration(seconds: 10),
  })  : _client = client ?? http.Client(),
        _timeout = timeout;

  Future<Map<String, dynamic>> _getJsonObject(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          ApiErrorType.server,
          'Server returned status ${response.statusCode}. Please retry.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(
          ApiErrorType.server,
          'Unexpected response format from server.',
        );
      }
      return decoded;
    } on TimeoutException {
      throw const ApiException(
        ApiErrorType.timeout,
        'Request timed out. Check your connection and tap Retry.',
      );
    } on SocketException {
      throw const ApiException(
        ApiErrorType.offline,
        'You appear to be offline. Connect to the internet and retry.',
      );
    } on http.ClientException {
      throw const ApiException(
        ApiErrorType.offline,
        'Network error occurred. Check your internet and retry.',
      );
    }
  }

  Future<List<dynamic>> _getJsonList(Uri uri) async {
    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode == 204) {
        return [];
      }
      if (response.statusCode != 200) {
        throw ApiException(
          ApiErrorType.server,
          'Server returned status ${response.statusCode}. Please retry.',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! List<dynamic>) {
        return [];
      }
      return decoded;
    } on TimeoutException {
      throw const ApiException(
        ApiErrorType.timeout,
        'Request timed out. Check your connection and tap Retry.',
      );
    } on SocketException {
      throw const ApiException(
        ApiErrorType.offline,
        'You appear to be offline. Connect to the internet and retry.',
      );
    } on http.ClientException {
      throw const ApiException(
        ApiErrorType.offline,
        'Network error occurred. Check your internet and retry.',
      );
    }
  }

  Future<List<CityLocation>> searchCities(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': trimmed,
      'count': '5',
      'language': 'en',
      'format': 'json',
    });

    final json = await _getJsonObject(uri);
    final results = json['results'] as List<dynamic>? ?? [];
    if (results.isEmpty) {
      throw const ApiException(
        ApiErrorType.empty,
        'No matching cities found. Try a different spelling.',
      );
    }
    return results
        .map((e) => CityLocation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<WeatherReport> fetchWeather(CityLocation city) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': city.latitude.toStringAsFixed(4),
      'longitude': city.longitude.toStringAsFixed(4),
      'current':
          'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'timezone': 'auto',
      'forecast_days': '5',
    });

    final json = await _getJsonObject(uri);
    return WeatherReport.fromOpenMeteoJson(json, city);
  }

  Future<List<PublicHoliday>> fetchUpcomingHolidays({
    String countryCode = 'EG',
    int? year,
  }) async {
    final targetYear = year ?? DateTime.now().year;
    final uri = Uri.https(
      'date.nager.at',
      '/api/v3/PublicHolidays/$targetYear/$countryCode',
    );

    final list = await _getJsonList(uri);
    if (list.isEmpty) {
      throw const ApiException(
        ApiErrorType.empty,
        'No public holidays returned for this country.',
      );
    }

    final holidays = list
        .map((e) => PublicHoliday.fromJson(e as Map<String, dynamic>))
        .where((h) => h.daysUntil >= 0)
        .toList();

    holidays.sort((a, b) => a.date.compareTo(b.date));
    return holidays;
  }
}
