import '../models/task.dart';

class ParsedTaskInput {
  final String title;
  final TaskPriority? priority;
  final TaskCategory? category;
  final DateTime? dueDate;
  final int? estimatedMinutes;

  const ParsedTaskInput({
    required this.title,
    this.priority,
    this.category,
    this.dueDate,
    this.estimatedMinutes,
  });

  bool get hasSmartTags =>
      priority != null ||
      category != null ||
      dueDate != null ||
      estimatedMinutes != null;
}

/// Parses natural-language quick-add input into structured task fields.
///
/// Examples:
///   "Submit AI report tomorrow !urgent #study 45m"
///   "Morning run monday 30m #health"
///   "Buy groceries in 2 days #errands !high"
class SmartTaskParser {
  static final RegExp _priorityBangRegex =
      RegExp(r'\B!(low|med|medium|high|urgent)\b', caseSensitive: false);
  static final RegExp _priorityCodeRegex =
      RegExp(r'\b(p[1-4])\b', caseSensitive: false);
  static final RegExp _categoryRegex = RegExp(
      r'\B#(work|study|personal|health|errands)\b',
      caseSensitive: false);
  static final RegExp _durationRegex =
      RegExp(r'\b(\d{1,3})\s*(m|min|mins|h|hr|hrs)\b', caseSensitive: false);
  static final RegExp _isoDateRegex = RegExp(r'\b(\d{4}-\d{2}-\d{2})\b');
  static final RegExp _inDaysRegex =
      RegExp(r'\bin\s+(\d{1,3})\s+days?\b', caseSensitive: false);
  static final RegExp _weekdayRegex = RegExp(
    r'\b(mon(?:day)?|tue(?:s(?:day)?)?|wed(?:nesday)?|thu(?:r(?:s(?:day)?)?)?|fri(?:day)?|sat(?:urday)?|sun(?:day)?)\b',
    caseSensitive: false,
  );

  static ParsedTaskInput parse(String raw, {DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    String working = raw.trim();

    TaskPriority? priority;
    TaskCategory? category;
    DateTime? dueDate;
    int? estimatedMinutes;

    // 1. Priority (!urgent, !high, !medium, !low, or p1..p4)
    final pBang = _priorityBangRegex.firstMatch(working);
    if (pBang != null) {
      final token = pBang.group(1)!.toLowerCase();
      if (token == 'urgent') priority = TaskPriority.urgent;
      if (token == 'high') priority = TaskPriority.high;
      if (token == 'med' || token == 'medium') priority = TaskPriority.medium;
      if (token == 'low') priority = TaskPriority.low;
      working = working.replaceFirst(pBang.group(0)!, '');
    } else {
      final pCode = _priorityCodeRegex.firstMatch(working);
      if (pCode != null) {
        final token = pCode.group(1)!.toLowerCase();
        if (token == 'p1') priority = TaskPriority.urgent;
        if (token == 'p2') priority = TaskPriority.high;
        if (token == 'p3') priority = TaskPriority.medium;
        if (token == 'p4') priority = TaskPriority.low;
        working = working.replaceFirst(pCode.group(0)!, '');
      }
    }

    // 2. Category (#work, #study, #personal, #health, #errands)
    final catMatch = _categoryRegex.firstMatch(working);
    if (catMatch != null) {
      category = TaskCategory.fromString(catMatch.group(1)!.toLowerCase());
      working = working.replaceFirst(catMatch.group(0)!, '');
    }

    // 3. Duration (30m, 45min, 2h, 1hr)
    final durMatch = _durationRegex.firstMatch(working);
    if (durMatch != null) {
      final value = int.tryParse(durMatch.group(1)!);
      final unit = durMatch.group(2)!.toLowerCase();
      if (value != null && value > 0) {
        estimatedMinutes = unit.startsWith('h') ? value * 60 : value;
      }
      working = working.replaceFirst(durMatch.group(0)!, '');
    }

    // 4. Due date (ISO date, in N days, today, tomorrow, next week, weekday)
    final isoMatch = _isoDateRegex.firstMatch(working);
    final inDaysMatch = _inDaysRegex.firstMatch(working);
    if (isoMatch != null) {
      final parsed = DateTime.tryParse(isoMatch.group(1)!);
      if (parsed != null) {
        dueDate = DateTime(parsed.year, parsed.month, parsed.day);
        working = working.replaceFirst(isoMatch.group(0)!, '');
      }
    } else if (inDaysMatch != null) {
      final days = int.tryParse(inDaysMatch.group(1)!);
      if (days != null && days >= 0) {
        dueDate = today.add(Duration(days: days));
        working = working.replaceFirst(inDaysMatch.group(0)!, '');
      }
    } else if (RegExp(r'\btoday\b', caseSensitive: false).hasMatch(working)) {
      dueDate = today;
      working = working.replaceFirst(
        RegExp(r'\btoday\b', caseSensitive: false),
        '',
      );
    } else if (RegExp(r'\btomorrow\b', caseSensitive: false)
        .hasMatch(working)) {
      dueDate = today.add(const Duration(days: 1));
      working = working.replaceFirst(
        RegExp(r'\btomorrow\b', caseSensitive: false),
        '',
      );
    } else if (RegExp(r'\bnext\s+week\b', caseSensitive: false)
        .hasMatch(working)) {
      dueDate = today.add(const Duration(days: 7));
      working = working.replaceFirst(
        RegExp(r'\bnext\s+week\b', caseSensitive: false),
        '',
      );
    } else {
      final wdMatch = _weekdayRegex.firstMatch(working);
      if (wdMatch != null) {
        final targetWeekday = _parseWeekday(wdMatch.group(1)!.toLowerCase());
        if (targetWeekday != null) {
          var delta = (targetWeekday - today.weekday) % 7;
          if (delta == 0) delta = 7;
          dueDate = today.add(Duration(days: delta));
          working = working.replaceFirst(wdMatch.group(0)!, '');
        }
      }
    }

    final cleanedTitle = working.replaceAll(RegExp(r'\s+'), ' ').trim();
    return ParsedTaskInput(
      title: cleanedTitle,
      priority: priority,
      category: category,
      dueDate: dueDate,
      estimatedMinutes: estimatedMinutes,
    );
  }

  static int? _parseWeekday(String token) {
    if (token.startsWith('mon')) return DateTime.monday;
    if (token.startsWith('tue')) return DateTime.tuesday;
    if (token.startsWith('wed')) return DateTime.wednesday;
    if (token.startsWith('thu')) return DateTime.thursday;
    if (token.startsWith('fri')) return DateTime.friday;
    if (token.startsWith('sat')) return DateTime.saturday;
    if (token.startsWith('sun')) return DateTime.sunday;
    return null;
  }
}
