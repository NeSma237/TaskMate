import 'package:flutter_test/flutter_test.dart';
import 'package:taskmate/models/task.dart';
import 'package:taskmate/utils/smart_parser.dart';

void main() {
  final ref = DateTime(2026, 12, 22, 10, 0); // Tuesday

  test('parses priority, category, duration, and tomorrow', () {
    final result = SmartTaskParser.parse(
      'Submit AI report tomorrow !urgent #study 45m',
      referenceDate: ref,
    );

    expect(result.title, 'Submit AI report');
    expect(result.priority, TaskPriority.urgent);
    expect(result.category, TaskCategory.study);
    expect(result.estimatedMinutes, 45);
    expect(result.dueDate, DateTime(2026, 12, 23));
    expect(result.hasSmartTags, isTrue);
  });

  test('parses p2 priority, hours, and in N days', () {
    final result = SmartTaskParser.parse(
      'Prepare demo slides p2 in 3 days #work 2h',
      referenceDate: ref,
    );

    expect(result.title, 'Prepare demo slides');
    expect(result.priority, TaskPriority.high);
    expect(result.category, TaskCategory.work);
    expect(result.estimatedMinutes, 120);
    expect(result.dueDate, DateTime(2026, 12, 25));
  });

  test('parses weekday name relative to reference date', () {
    final result = SmartTaskParser.parse(
      'Morning run monday 30m #health',
      referenceDate: ref,
    );

    expect(result.title, 'Morning run');
    expect(result.category, TaskCategory.health);
    expect(result.estimatedMinutes, 30);
    expect(result.dueDate, DateTime(2026, 12, 28));
  });

  test('returns clean title when no smart tags exist', () {
    final result = SmartTaskParser.parse(
      'Read chapter 4 notes',
      referenceDate: ref,
    );

    expect(result.title, 'Read chapter 4 notes');
    expect(result.hasSmartTags, isFalse);
    expect(result.priority, isNull);
    expect(result.category, isNull);
    expect(result.dueDate, isNull);
    expect(result.estimatedMinutes, isNull);
  });
}
