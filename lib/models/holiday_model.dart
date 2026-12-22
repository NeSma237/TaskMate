class PublicHoliday {
  final DateTime date;
  final String localName;
  final String name;
  final String countryCode;
  final bool isGlobal;

  const PublicHoliday({
    required this.date,
    required this.localName,
    required this.name,
    required this.countryCode,
    required this.isGlobal,
  });

  factory PublicHoliday.fromJson(Map<String, dynamic> json) {
    return PublicHoliday(
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      localName: json['localName'] as String? ?? '',
      name: json['name'] as String? ?? 'Holiday',
      countryCode: json['countryCode'] as String? ?? '',
      isGlobal: json['global'] as bool? ?? true,
    );
  }

  int get daysUntil {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.difference(today).inDays;
  }
}
