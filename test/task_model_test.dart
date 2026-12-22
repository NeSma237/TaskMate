import 'package:flutter_test/flutter_test.dart';
import 'package:taskmate/models/task.dart';

void main() {
  final now = DateTime(2026, 12, 22, 12, 0);

  test('smartScore ranks overdue urgent higher than future low task', () {
    final urgentOverdue = Task(
      id: '1',
      title: 'Overdue report',
      priority: TaskPriority.urgent,
      dueDate: DateTime(2026, 12, 20),
      createdAt: now,
    );

    final lowFuture = Task(
      id: '2',
      title: 'Later errand',
      priority: TaskPriority.low,
      dueDate: DateTime(2026, 12, 29),
      createdAt: now,
    );

    expect(urgentOverdue.isOverdueAt(now), isTrue);
    expect(lowFuture.isOverdueAt(now), isFalse);
    expect(
      urgentOverdue.smartScoreAt(now),
      greaterThan(lowFuture.smartScoreAt(now)),
    );
  });

  test('JSON round-trip preserves task fields and subtasks', () {
    final original = Task(
      id: 'task-42',
      title: 'Ship TaskMate v1',
      notes: 'Include unit tests and README',
      category: TaskCategory.work,
      priority: TaskPriority.high,
      dueDate: DateTime(2026, 12, 24),
      createdAt: now,
      estimatedMinutes: 30,
      subtasks: const [
        SubTask(id: 'sub-1', title: 'Run tests', isCompleted: true),
        SubTask(id: 'sub-2', title: 'Push to GitHub', isCompleted: false),
      ],
    );

    final restored = Task.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.category, TaskCategory.work);
    expect(restored.priority, TaskPriority.high);
    expect(restored.estimatedMinutes, 30);
    expect(restored.subtasks.length, 2);
    expect(restored.subtaskProgress, 0.5);
  });
}
