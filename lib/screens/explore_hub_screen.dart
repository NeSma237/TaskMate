import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/holiday_model.dart';
import '../models/task.dart';
import '../providers/external_api_provider.dart';
import '../providers/task_provider.dart';

class ExploreHubScreen extends StatefulWidget {
  const ExploreHubScreen({super.key});

  @override
  State<ExploreHubScreen> createState() => _ExploreHubScreenState();
}

class _ExploreHubScreenState extends State<ExploreHubScreen> {
  final _cityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final api = context.read<ExternalApiProvider>();
      if (api.weather == null && !api.weatherLoading) {
        api.loadAll();
      }
    });
  }

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _addHolidayTask(PublicHoliday holiday) async {
    final tasks = context.read<TaskProvider>();
    await tasks.addTask(
      title: 'Prepare for ${holiday.name}',
      notes: 'Public holiday (${holiday.localName}) · ${holiday.countryCode}',
      category: TaskCategory.personal,
      priority: TaskPriority.medium,
      dueDate: holiday.date,
      estimatedMinutes: 30,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added "${holiday.name}" to your tasks.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final api = context.watch<ExternalApiProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Hub',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh live data',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: api.loadAll,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: api.loadAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
          children: [
            // City Search Bar (Open-Meteo Geocoding API)
            TextField(
              controller: _cityController,
              textInputAction: TextInputAction.search,
              onSubmitted: api.searchCities,
              decoration: InputDecoration(
                hintText: 'Search city for weather (e.g. Cairo, London)...',
                prefixIcon: const Icon(Icons.location_on_outlined),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_cityController.text.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _cityController.clear();
                          api.clearCitySearch();
                        },
                      ),
                    IconButton(
                      icon: const Icon(Icons.search_rounded),
                      onPressed: () => api.searchCities(_cityController.text),
                    ),
                  ],
                ),
              ),
            ),
            if (api.citySearching) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            if (api.citySearchError != null) ...[
              const SizedBox(height: 8),
              Text(
                api.citySearchError!,
                style: TextStyle(
                  color: theme.colorScheme.error,
                  fontSize: 12.5,
                ),
              ),
            ],
            if (api.cityResults.isNotEmpty) ...[
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: api.cityResults.map((city) {
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_rounded, size: 18),
                      title: Text(city.name),
                      subtitle: Text(city.country),
                      onTap: () {
                        _cityController.clear();
                        api.clearCitySearch();
                        api.loadWeather(city: city);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 14),

            // Live Weather Card (Open-Meteo Forecast API)
            _buildWeatherSection(context, api),
            const SizedBox(height: 18),

            // Public Holidays Section (Nager.Date API)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Upcoming Holidays',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: api.selectedCountryCode,
                    items: ExternalApiProvider.supportedCountries.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ),
                        )
                        .toList(),
                    onChanged: (code) {
                      if (code != null) {
                        api.loadHolidays(countryCode: code);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _buildHolidaysSection(context, api),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherSection(
    BuildContext context,
    ExternalApiProvider api,
  ) {
    final theme = Theme.of(context);

    if (api.weatherLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Center(
            child: Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Loading live weather forecast...'),
              ],
            ),
          ),
        ),
      );
    }

    if (api.weatherError != null || api.weather == null) {
      return _ErrorRetryCard(
        icon: Icons.cloud_off_rounded,
        title: 'Weather unavailable',
        message: api.weatherError ?? 'Unable to load weather right now.',
        onRetry: api.loadWeather,
      );
    }

    final report = api.weather!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${report.city.name}, ${report.city.country}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        report.conditionLabel,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${report.temperatureC.round()}°C',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                Text(
                  'Wind: ${report.windSpeedKmh.round()} km/h',
                  style: theme.textTheme.bodySmall,
                ),
                Text(
                  'Humidity: ${report.relativeHumidity}%',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      report.smartTaskAdvice,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (report.dailyForecast.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: report.dailyForecast.map((day) {
                  return Expanded(
                    child: Column(
                      children: [
                        Text(
                          DateFormat('E').format(day.date),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.maxTempC.round()}°',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${day.minTempC.round()}°',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHolidaysSection(
    BuildContext context,
    ExternalApiProvider api,
  ) {
    final theme = Theme.of(context);

    if (api.holidaysLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (api.holidaysError != null) {
      return _ErrorRetryCard(
        icon: Icons.event_busy_rounded,
        title: 'Holidays unavailable',
        message: api.holidaysError!,
        onRetry: api.loadHolidays,
      );
    }

    return Column(
      children: api.holidays.take(8).map((holiday) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    theme.colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(
                  Icons.event_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              title: Text(
                holiday.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${DateFormat('EEE, MMM d, y').format(holiday.date)} · '
                '${holiday.daysUntil == 0 ? 'Today' : 'in ${holiday.daysUntil}d'}',
              ),
              trailing: TextButton.icon(
                onPressed: () => _addHolidayTask(holiday),
                icon: const Icon(Icons.add_task_rounded, size: 16),
                label: const Text('Add'),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ErrorRetryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onRetry;

  const _ErrorRetryCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 32, color: theme.colorScheme.error),
            const SizedBox(height: 8),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
