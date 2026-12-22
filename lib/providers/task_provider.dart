import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/task_storage_service.dart';

enum TaskFilter {
  all,
  today,
  upcoming,
  completed;

  String get label {
    switch (this) {
      case TaskFilter.all:
        return 'All';
      case TaskFilter.today:
        return 'Today';
      case TaskFilter.upcoming:
        return 'Upcoming';
      case TaskFilter.completed:
        return 'Done';
    }
  }
}

enum TaskSort {
  smart,
  dueDate,
  priority,
  newest;

  String get label {
    switch (this) {
      case TaskSort.smart:
        return 'Smart Score';
      case TaskSort.dueDate:
        return 'Due Date';
      case TaskSort.priority:
        return 'Priority';
      case TaskSort.newest:
        return 'Newest';
    }
  }
}

class TaskProvider extends ChangeNotifier {
  final TaskStorageService _storage;
  final Uuid _uuid = const Uuid();

  List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  TaskCategory? _selectedCategory;
  TaskSort _sort = TaskSort.smart;
  String _searchQuery = '';
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoaded = false;

  TaskProvider({TaskStorageService? storage})
      : _storage = storage ?? TaskStorageService();

  bool get isLoaded => _isLoaded;
  List<Task> get allTasks => List.unmodifiable(_tasks);
  TaskFilter get filter => _filter;
  TaskCategory? get selectedCategory => _selectedCategory;
  TaskSort get sort => _sort;
  String get searchQuery => _searchQuery;
  ThemeMode get themeMode => _themeMode;

  Future<void> initialize() async {
    _tasks = await _storage.loadTasks();
    _themeMode = await _storage.loadThemeMode();
    _isLoaded = true;
    notifyListeners();
  }

  void setFilter(TaskFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void setCategory(TaskCategory? category) {
    if (_selectedCategory == category) {
      _selectedCategory = null;
    } else {
      _selectedCategory = category;
    }
    notifyListeners();
  }

  void setSort(TaskSort value) {
    if (_sort == value) return;
    _sort = value;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storage.saveThemeMode(mode);
    notifyListeners();
  }

  List<Task> get visibleTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final query = _searchQuery.trim().toLowerCase();

    final filtered = _tasks.where((task) {
      // Tab filter
      switch (_filter) {
        case TaskFilter.all:
          if (task.isCompleted) return false;
          break;
        case TaskFilter.today:
          if (task.isCompleted) return false;
          if (!task.isDueTodayAt(now) && !task.isOverdueAt(now)) return false;
          break;
        case TaskFilter.upcoming:
          if (task.isCompleted || task.dueDate == null) return false;
          final dueDay = DateTime(
            task.dueDate!.year,
            task.dueDate!.month,
            task.dueDate!.day,
          );
          if (!dueDay.isAfter(today)) return false;
          break;
        case TaskFilter.completed:
          if (!task.isCompleted) return false;
          break;
      }

      // Category filter
      if (_selectedCategory != null && task.category != _selectedCategory) {
        return false;
      }

      // Search query
      if (query.isNotEmpty) {
        final inTitle = task.title.toLowerCase().contains(query);
        final inNotes = task.notes.toLowerCase().contains(query);
        final inCategory = task.category.label.toLowerCase().contains(query);
        if (!inTitle && !inNotes && !inCategory) return false;
      }

      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (_sort) {
        case TaskSort.smart:
          final scoreCmp = b.smartScoreAt(now).compareTo(a.smartScoreAt(now));
          if (scoreCmp != 0) return scoreCmp;
          return _compareDueDates(a.dueDate, b.dueDate);
        case TaskSort.dueDate:
          final dueCmp = _compareDueDates(a.dueDate, b.dueDate);
          if (dueCmp != 0) return dueCmp;
          return b.priority.weight.compareTo(a.priority.weight);
        case TaskSort.priority:
          final priCmp = b.priority.weight.compareTo(a.priority.weight);
          if (priCmp != 0) return priCmp;
          return _compareDueDates(a.dueDate, b.dueDate);
        case TaskSort.newest:
          return b.createdAt.compareTo(a.createdAt);
      }
    });

    return filtered;
  }

  int _compareDueDates(DateTime? a, DateTime? b) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return a.compareTo(b);
  }

  // Analytics & Smart Picks
  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;
  int get dueTodayCount =>
      _tasks.where((t) => !t.isCompleted && t.isDueToday).length;
  int get completedTodayCount {
    final now = DateTime.now();
    return _tasks.where((t) {
      if (!t.isCompleted || t.completedAt == null) return false;
      return t.completedAt!.year == now.year &&
          t.completedAt!.month == now.month &&
          t.completedAt!.day == now.day;
    }).length;
  }

  int get highPriorityPendingCount => _tasks
      .where((t) =>
          !t.isCompleted &&
          (t.priority == TaskPriority.high ||
              t.priority == TaskPriority.urgent))
      .length;

  double get completionRate {
    if (_tasks.isEmpty) return 0.0;
    return completedCount / _tasks.length;
  }

  Task? get recommendedFocusTask {
    final pending = _tasks.where((t) => !t.isCompleted).toList();
    if (pending.isEmpty) return null;
    final now = DateTime.now();
    pending.sort((a, b) => b.smartScoreAt(now).compareTo(a.smartScoreAt(now)));
    return pending.first;
  }

  Map<TaskCategory, int> get pendingByCategory {
    final map = <TaskCategory, int>{
      for (final c in TaskCategory.values) c: 0,
    };
    for (final task in _tasks.where((t) => !t.isCompleted)) {
      map[task.category] = (map[task.category] ?? 0) + 1;
    }
    return map;
  }

  Map<TaskPriority, int> get pendingByPriority {
    final map = <TaskPriority, int>{
      for (final p in TaskPriority.values) p: 0,
    };
    for (final task in _tasks.where((t) => !t.isCompleted)) {
      map[task.priority] = (map[task.priority] ?? 0) + 1;
    }
    return map;
  }

  List<int> get last7DaysCompletedCounts {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (index) {
      final day = today.subtract(Duration(days: 6 - index));
      return _tasks.where((t) {
        if (!t.isCompleted || t.completedAt == null) return false;
        return t.completedAt!.year == day.year &&
            t.completedAt!.month == day.month &&
            t.completedAt!.day == day.day;
      }).length;
    });
  }

  // Mutations
  Future<void> addTask({
    required String title,
    String notes = '',
    TaskCategory category = TaskCategory.personal,
    TaskPriority priority = TaskPriority.medium,
    DateTime? dueDate,
    List<SubTask> subtasks = const [],
    int? estimatedMinutes,
  }) async {
    final task = Task(
      id: _uuid.v4(),
      title: title.trim(),
      notes: notes.trim(),
      category: category,
      priority: priority,
      dueDate: dueDate,
      createdAt: DateTime.now(),
      subtasks: subtasks,
      estimatedMinutes: estimatedMinutes,
    );
    _tasks.insert(0, task);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> updateTask(Task updated) async {
    final idx = _tasks.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _tasks[idx] = updated;
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final current = _tasks[idx];
    final nextCompleted = !current.isCompleted;
    _tasks[idx] = current.copyWith(
      isCompleted: nextCompleted,
      completedAt: nextCompleted ? DateTime.now() : null,
      clearCompletedAt: !nextCompleted,
    );
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> toggleSubTask(String taskId, String subTaskId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return;
    final current = _tasks[idx];
    final updatedSubs = current.subtasks.map((s) {
      if (s.id == subTaskId) {
        return s.copyWith(isCompleted: !s.isCompleted);
      }
      return s;
    }).toList();
    _tasks[idx] = current.copyWith(subtasks: updatedSubs);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<Task?> deleteTask(String taskId) async {
    final idx = _tasks.indexWhere((t) => t.id == taskId);
    if (idx == -1) return null;
    final removed = _tasks.removeAt(idx);
    await _storage.saveTasks(_tasks);
    notifyListeners();
    return removed;
  }

  Future<void> restoreTask(Task task) async {
    _tasks.insert(0, task);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    _tasks.removeWhere((t) => t.isCompleted);
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }

  Future<void> resetSampleTasks() async {
    _tasks = TaskStorageService.sampleTasks();
    await _storage.saveTasks(_tasks);
    notifyListeners();
  }
}
