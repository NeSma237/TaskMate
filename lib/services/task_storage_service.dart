import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class TaskStorageService {
  static const String _tasksKey = 'taskmate_tasks_v1';
  static const String _themeModeKey = 'taskmate_theme_mode_v1';

  Future<List<Task>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tasksKey);
    if (raw == null) {
      final defaults = sampleTasks();
      await saveTasks(defaults);
      return defaults;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Task.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return sampleTasks();
    }
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_tasksKey, encoded);
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_themeModeKey);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  static List<Task> sampleTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      Task(
        id: 'sample-1',
        title: 'Finalize AI Lab report slides',
        notes: 'Double-check evaluation metrics and add conclusion bullet.',
        category: TaskCategory.study,
        priority: TaskPriority.urgent,
        dueDate: today,
        createdAt: now.subtract(const Duration(days: 2)),
        estimatedMinutes: 45,
        subtasks: const [
          SubTask(
            id: 's1-1',
            title: 'Verify confusion matrix chart',
            isCompleted: true,
          ),
          SubTask(
            id: 's1-2',
            title: 'Export PDF backup',
            isCompleted: false,
          ),
          SubTask(
            id: 's1-3',
            title: 'Upload to course portal',
            isCompleted: false,
          ),
        ],
      ),
      Task(
        id: 'sample-2',
        title: 'Review pull request for mobile UI',
        notes: 'Check spacing on small screens and dark mode contrast.',
        category: TaskCategory.work,
        priority: TaskPriority.high,
        dueDate: today,
        createdAt: now.subtract(const Duration(days: 1)),
        estimatedMinutes: 20,
      ),
      Task(
        id: 'sample-3',
        title: 'Reply to teammate email about demo',
        notes: 'Confirm presentation time slot for Thursday.',
        category: TaskCategory.work,
        priority: TaskPriority.high,
        dueDate: today.subtract(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(days: 3)),
        estimatedMinutes: 10,
      ),
      Task(
        id: 'sample-4',
        title: '30-minute evening walk',
        notes: 'Take a break away from the laptop.',
        category: TaskCategory.health,
        priority: TaskPriority.medium,
        dueDate: today.add(const Duration(days: 1)),
        createdAt: now.subtract(const Duration(hours: 8)),
        estimatedMinutes: 30,
      ),
      Task(
        id: 'sample-5',
        title: 'Pick up groceries for the week',
        category: TaskCategory.errands,
        priority: TaskPriority.low,
        dueDate: today.add(const Duration(days: 2)),
        createdAt: now.subtract(const Duration(hours: 5)),
        estimatedMinutes: 40,
        subtasks: const [
          SubTask(id: 's5-1', title: 'Coffee & oats', isCompleted: false),
          SubTask(id: 's5-2', title: 'Fresh fruit', isCompleted: false),
        ],
      ),
      Task(
        id: 'sample-6',
        title: 'Organize desktop project folders',
        category: TaskCategory.personal,
        priority: TaskPriority.low,
        dueDate: today.subtract(const Duration(days: 1)),
        isCompleted: true,
        createdAt: now.subtract(const Duration(days: 4)),
        completedAt: now.subtract(const Duration(hours: 3)),
        estimatedMinutes: 15,
      ),
    ];
  }
}
