import 'package:flutter_test/flutter_test.dart';
import 'package:taskmate/models/holiday_model.dart';
import 'package:taskmate/models/weather_model.dart';

void main() {
  test('WeatherReport.fromOpenMeteoJson parses nested payload correctly', () {
    final sampleJson = {
      'current': {
        'temperature_2m': 24.5,
        'relative_humidity_2m': 58,
        'weather_code': 1,
        'wind_speed_10m': 14.2,
      },
      'daily': {
        'time': ['2026-12-22', '2026-12-23'],
        'temperature_2m_max': [25.0, 23.0],
        'temperature_2m_min': [16.0, 15.0],
        'weather_code': [0, 61],
      },
    };

    final report = WeatherReport.fromOpenMeteoJson(
      sampleJson,
      CityLocation.defaultCity,
    );

    expect(report.city.name, 'Alexandria');
    expect(report.temperatureC, 24.5);
    expect(report.relativeHumidity, 58);
    expect(report.windSpeedKmh, 14.2);
    expect(report.conditionLabel, 'Partly cloudy');
    expect(report.dailyForecast.length, 2);
    expect(report.dailyForecast[1].conditionLabel, 'Rain');
    expect(report.smartTaskAdvice, isNotEmpty);
  });

  test('PublicHoliday.fromJson parses holiday fields accurately', () {
    final holiday = PublicHoliday.fromJson({
      'date': '2026-12-25',
      'localName': 'Sample Local',
      'name': 'Sample Holiday',
      'countryCode': 'EG',
      'global': true,
    });

    expect(holiday.name, 'Sample Holiday');
    expect(holiday.localName, 'Sample Local');
    expect(holiday.countryCode, 'EG');
    expect(holiday.isGlobal, isTrue);
  });
}
