class CityLocation {
  final String name;
  final String country;
  final double latitude;
  final double longitude;

  const CityLocation({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
  });

  factory CityLocation.fromJson(Map<String, dynamic> json) {
    return CityLocation(
      name: json['name'] as String? ?? 'Unknown',
      country: json['country'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static const CityLocation defaultCity = CityLocation(
    name: 'Alexandria',
    country: 'Egypt',
    latitude: 31.2001,
    longitude: 29.9187,
  );
}

class DailyForecast {
  final DateTime date;
  final double maxTempC;
  final double minTempC;
  final int weatherCode;

  const DailyForecast({
    required this.date,
    required this.maxTempC,
    required this.minTempC,
    required this.weatherCode,
  });

  String get conditionLabel => WeatherReport.describeCode(weatherCode);
}

class WeatherReport {
  final CityLocation city;
  final double temperatureC;
  final double windSpeedKmh;
  final int weatherCode;
  final int relativeHumidity;
  final List<DailyForecast> dailyForecast;
  final DateTime fetchedAt;

  const WeatherReport({
    required this.city,
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.relativeHumidity,
    required this.dailyForecast,
    required this.fetchedAt,
  });

  String get conditionLabel => describeCode(weatherCode);

  /// Generates a practical task-planning suggestion based on live weather.
  String get smartTaskAdvice {
    if (weatherCode >= 61) {
      return 'Rainy conditions — ideal time for indoor study, coding, or backlog cleanup.';
    }
    if (windSpeedKmh > 30) {
      return 'Windy outside — consider moving outdoor errands to another day.';
    }
    if (temperatureC >= 35) {
      return 'Very warm — schedule errands in the early evening and stay hydrated.';
    }
    if (temperatureC >= 18 && temperatureC <= 28) {
      return 'Pleasant weather — great window for outdoor errands or a focus walk.';
    }
    return 'Comfortable conditions for balancing errands and deep work sessions.';
  }

  factory WeatherReport.fromOpenMeteoJson(
    Map<String, dynamic> json,
    CityLocation city,
  ) {
    final current = json['current'] as Map<String, dynamic>? ?? {};
    final daily = json['daily'] as Map<String, dynamic>? ?? {};
    final times = (daily['time'] as List<dynamic>? ?? []).cast<String>();
    final maxTemps = (daily['temperature_2m_max'] as List<dynamic>? ?? []);
    final minTemps = (daily['temperature_2m_min'] as List<dynamic>? ?? []);
    final codes = (daily['weather_code'] as List<dynamic>? ?? []);

    final forecasts = <DailyForecast>[];
    for (var i = 0; i < times.length && i < 5; i++) {
      forecasts.add(
        DailyForecast(
          date: DateTime.tryParse(times[i]) ?? DateTime.now(),
          maxTempC: i < maxTemps.length
              ? (maxTemps[i] as num?)?.toDouble() ?? 0.0
              : 0.0,
          minTempC: i < minTemps.length
              ? (minTemps[i] as num?)?.toDouble() ?? 0.0
              : 0.0,
          weatherCode:
              i < codes.length ? (codes[i] as num?)?.toInt() ?? 0 : 0,
        ),
      );
    }

    return WeatherReport(
      city: city,
      temperatureC: (current['temperature_2m'] as num?)?.toDouble() ?? 0.0,
      windSpeedKmh: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
      weatherCode: (current['weather_code'] as num?)?.toInt() ?? 0,
      relativeHumidity:
          (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      dailyForecast: forecasts,
      fetchedAt: DateTime.now(),
    );
  }

  static String describeCode(int code) {
    if (code == 0) return 'Clear sky';
    if (code <= 3) return 'Partly cloudy';
    if (code <= 48) return 'Foggy';
    if (code <= 57) return 'Drizzle';
    if (code <= 67) return 'Rain';
    if (code <= 77) return 'Snow';
    if (code <= 82) return 'Rain showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Cloudy';
  }
}
