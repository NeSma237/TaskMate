import 'package:flutter/material.dart';

enum TaskPriority {
  low,
  medium,
  high,
  urgent;

  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.urgent:
        return 'Urgent';
    }
  }

  int get weight {
    switch (this) {
      case TaskPriority.low:
        return 10;
      case TaskPriority.medium:
        return 25;
      case TaskPriority.high:
        return 45;
      case TaskPriority.urgent:
        return 70;
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.low:
        return const Color(0xFF10B981);
      case TaskPriority.medium:
        return const Color(0xFF3B82F6);
      case TaskPriority.high:
        return const Color(0xFFF59E0B);
      case TaskPriority.urgent:
        return const Color(0xFFEF4444);
    }
  }

  static TaskPriority fromString(String? value) {
    return TaskPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

enum TaskCategory {
  work,
  study,
  personal,
  health,
  errands;

  String get label {
    switch (this) {
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.study:
        return 'Study';
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.health:
        return 'Health';
      case TaskCategory.errands:
        return 'Errands';
    }
  }

  IconData get icon {
    switch (this) {
      case TaskCategory.work:
        return Icons.work_outline_rounded;
      case TaskCategory.study:
        return Icons.school_outlined;
      case TaskCategory.personal:
        return Icons.person_outline_rounded;
      case TaskCategory.health:
        return Icons.favorite_outline_rounded;
      case TaskCategory.errands:
        return Icons.shopping_bag_outlined;
    }
  }

  Color get color {
    switch (this) {
      case TaskCategory.work:
        return const Color(0xFF6366F1);
      case TaskCategory.study:
        return const Color(0xFF8B5CF6);
      case TaskCategory.personal:
        return const Color(0xFF0EA5E9);
      case TaskCategory.health:
        return const Color(0xFF10B981);
      case TaskCategory.errands:
        return const Color(0xFFF97316);
    }
  }

  static TaskCategory fromString(String? value) {
    return TaskCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => TaskCategory.personal,
    );
  }
}

class SubTask {
  final String id;
  final String title;
  final bool isCompleted;

  const SubTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  SubTask copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return SubTask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
    };
  }

  factory SubTask.fromJson(Map<String, dynamic> json) {
    return SubTask(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

class Task {
  final String id;
  final String title;
  final String notes;
  final TaskCategory category;
  final TaskPriority priority;
  final DateTime? dueDate;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;
  final List<SubTask> subtasks;
  final int? estimatedMinutes;
  final String? attachmentUrl;
  final String? attachmentName;

  const Task({
    required this.id,
    required this.title,
    this.notes = '',
    this.category = TaskCategory.personal,
    this.priority = TaskPriority.medium,
    this.dueDate,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
    this.subtasks = const [],
    this.estimatedMinutes,
    this.attachmentUrl,
    this.attachmentName,
  });

  bool isOverdueAt(DateTime now) {
    if (isCompleted || dueDate == null) return false;
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return dueDay.isBefore(today);
  }

  bool get isOverdue => isOverdueAt(DateTime.now());

  bool isDueTodayAt(DateTime now) {
    if (dueDate == null) return false;
    return dueDate!.year == now.year &&
        dueDate!.month == now.month &&
        dueDate!.day == now.day;
  }

  bool get isDueToday => isDueTodayAt(DateTime.now());

  double get subtaskProgress {
    if (subtasks.isEmpty) return isCompleted ? 1.0 : 0.0;
    final done = subtasks.where((s) => s.isCompleted).length;
    return done / subtasks.length;
  }

  /// Computes a deterministic urgency score for Smart Sorting and Focus picks.
  int smartScoreAt(DateTime now) {
    if (isCompleted) return -1;
    int score = priority.weight;

    if (dueDate != null) {
      final today = DateTime(now.year, now.month, now.day);
      final dueDay = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
      final daysUntil = dueDay.difference(today).inDays;

      if (daysUntil < 0) {
        score += 50 + (-daysUntil * 5).clamp(0, 30);
      } else if (daysUntil == 0) {
        score += 40;
      } else if (daysUntil == 1) {
        score += 28;
      } else if (daysUntil <= 3) {
        score += 18;
      } else if (daysUntil <= 7) {
        score += 8;
      }
    }

    if (subtasks.isNotEmpty && subtaskProgress > 0 && subtaskProgress < 1) {
      score += 6;
    }

    if (estimatedMinutes != null && estimatedMinutes! <= 20) {
      score += 4;
    }

    return score;
  }

  int get smartScore => smartScoreAt(DateTime.now());

  Task copyWith({
    String? id,
    String? title,
    String? notes,
    TaskCategory? category,
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    List<SubTask>? subtasks,
    int? estimatedMinutes,
    bool clearEstimatedMinutes = false,
    String? attachmentUrl,
    String? attachmentName,
    bool clearAttachment = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      subtasks: subtasks ?? this.subtasks,
      estimatedMinutes: clearEstimatedMinutes
          ? null
          : (estimatedMinutes ?? this.estimatedMinutes),
      attachmentUrl:
          clearAttachment ? null : (attachmentUrl ?? this.attachmentUrl),
      attachmentName:
          clearAttachment ? null : (attachmentName ?? this.attachmentName),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'category': category.name,
      'priority': priority.name,
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'subtasks': subtasks.map((s) => s.toJson()).toList(),
      'estimatedMinutes': estimatedMinutes,
      'attachmentUrl': attachmentUrl,
      'attachmentName': attachmentName,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    final rawSubtasks = json['subtasks'] as List<dynamic>? ?? [];
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: json['notes'] as String? ?? '',
      category: TaskCategory.fromString(json['category'] as String?),
      priority: TaskPriority.fromString(json['priority'] as String?),
      dueDate: json['dueDate'] != null
          ? DateTime.tryParse(json['dueDate'] as String)
          : null,
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      subtasks: rawSubtasks
          .map((e) => SubTask.fromJson(e as Map<String, dynamic>))
          .toList(),
      estimatedMinutes: json['estimatedMinutes'] as int?,
      attachmentUrl: json['attachmentUrl'] as String?,
      attachmentName: json['attachmentName'] as String?,
    );
  }
}
